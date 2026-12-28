# Vehicle Deactivation Saga

Vehicle Management coordinates a vehicle deactivation or reactivation with a Scheduling booking block, so a vehicle is never taken out of service while lessons depend on it. Fleet maintenance is excluded by the business analysis (section 2.3) and is not part of the system; the `maintenance` table and the `UnderMaintenance` status are reserved and unused.

## Steps

| Operation status | Meaning |
|---|---|
| `Pending` | Request stored; a deactivation goes to `Blocking`, a reactivation straight to `ApplyingVehicleState` |
| `Blocking` | Vehicle Management asks Scheduling for a booking block |
| `SchedulingBlocked` | The block is active; no new reservation of the vehicle is accepted |
| `ApplyingVehicleState` | Authority and the block are re-verified; the vehicle state and the outbox event are written in one transaction |
| `ReleasingBlock` | Reactivation: the block is released after the vehicle is active. Deactivation: the block is given back after a final refusal |
| `Completed` | The requested state is in effect |
| `Rejected` | Scheduling found lessons that still use the vehicle, the vehicle already has an active block (`VEHICLE_ALREADY_BLOCKED`), or the change was refused for good; the vehicle is unchanged |
| `NeedsRecovery` | A step failed transiently; it is retried from the same step with exponential back-off (at most about 4.5 minutes between attempts) |

Before blocking, Scheduling asks Vehicle Management to confirm the vehicle's ownership; each step first reads the outcome by operation and only then sends the command. The Scheduling steps need `Scheduling:Enabled` in Vehicle Management and `VehicleDeactivated` is published only with `Workers:OutboxEnabled`; both are off in the service's settings and on in the local stack.

Implementation: `Vairas.VehicleManagement.Business/Services/StateChangeProcessor.cs`, `Vairas.Scheduling.Business/Services/VehicleBlockService.cs`. Contract: [ADR-007](../../../Communication/Api/docs/ADR-007-saga-rest-contracts.md).

## Diagram

```mermaid
sequenceDiagram
    actor Admin
    participant V as Vehicle Management / Saga
    participant VDB as Vehicle DB
    participant S as Scheduling
    participant SDB as Scheduling DB
    participant MQ as Azure Service Bus

    Admin->>V: POST state-change-operations (Deactivate, Idempotency-Key, expectedVehicleRevision)
    V->>VDB: Persist Pending operation
    V-->>Admin: 202 Accepted + operationId
    Note over V: Background worker advances the operation step by step

    V->>S: POST /internal/v1/vehicle-blocks (schoolId, operationId, vehicleId)
    S->>SDB: BEGIN, lock vehicle guard row
    S->>SDB: Check active reservations ending in the future and existing blocks

    alt Lessons or assessments still use the vehicle
        S->>SDB: Save Rejected outcome + commit
        S-->>V: 409 FUTURE_LESSONS_EXIST
        V->>VDB: Mark operation Rejected
        Note over Admin,V: Administrator reschedules the affected lessons first
    else Vehicle is free
        S->>SDB: Save block + outcome + commit
        S-->>V: 201 Active (blockId)
        V->>VDB: SchedulingBlocked
        V->>S: GET block outcome (re-verify before the change)
        V->>VDB: Vehicle Inactive + Completed + Outbox atomically
        VDB-->>MQ: Publish VehicleDeactivated from Outbox
    end

    opt Reply lost or dependency unavailable
        Note over V,S: NeedsRecovery: read the stored outcome by operationId, then retry with back-off
        Note over V,S: The protective block is kept while the outcome is uncertain
    end

    opt Change refused for good after the block (actor lost the right)
        V->>S: POST vehicle-blocks/{blockId}/release (CompensateFailedTransition)
        V->>VDB: Mark operation Rejected, vehicle stays Active
    end

    Note over Admin,MQ: Reactivation: Vehicle Active + Outbox (VehicleActivated) first, then release of the block (Reactivated)
```

[Back to architecture overview](../../README.md)
