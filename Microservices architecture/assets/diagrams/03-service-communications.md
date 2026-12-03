# Service Communications

Inter-service HTTPS/REST calls and asynchronous domain events delivered through Azure Service Bus. Solid arrows denote synchronous calls; dashed arrows denote event publication or consumption.

## Diagram

```mermaid
flowchart TB
    CHAT["Chat Backend"]
    MODEL["Azure OpenAI deployment<br/>(local: deterministic double)"]
    MCP["Vairas MCP Server<br/>Tool allowlist and auth context"]
    GW["YARP Gateway<br/>184 public routes"]
    subgraph CORE["Service-to-service HTTPS / REST (every service also asks Authentication for workload tokens and session validation, and User Management for the caller's profile)"]
        SCHOOL["School Management"]
        USER["User Management"]
        AUTH["Authentication"]
        SCHED["Scheduling"]
        VEH["Vehicle Management"]
        LEARN["Learning Tracking"]
        DOC["Document Management"]
        NOTIF["Notifications"]
    end
    SB{{"Azure Service Bus<br/>5 topics / 8 consumer subscriptions"}}
    CHAT <-->|Model inference| MODEL
    CHAT -->|MCP tools, delegated user token| MCP
    CHAT -->|Assistant access| SCHOOL
    MCP -->|Business REST via gateway; principal and school scope| GW
    MCP -->|Assistant access| SCHOOL
    MCP -->|Recovery lookup of a confirmed action| SCHED
    CHAT -->|Caller profile via the Gateway| GW
    GW -->|Authorized API routing| SCHOOL & USER & AUTH & SCHED & VEH & LEARN & DOC & NOTIF
    USER -->|Profile provisioning authority| SCHOOL
    SCHOOL -->|Status, role bindings, display names for administrators| USER
    SCHOOL -->|Two-phase eligibility change, lesson impacts| SCHED
    SCHOOL -->|Programme applicability, completion evidence| LEARN
    SCHED -->|Access, snapshots, coordination, draft references| SCHOOL
    SCHED -->|Vehicle ownership and eligibility| VEH
    SCHED -->|Planning inputs, training requirement, assessment evidence| LEARN
    SCHED -->|Was this exact lesson action confirmed?| CHAT
    VEH -->|Vehicle authority| SCHOOL
    VEH -->|Deactivation Saga block / release| SCHED
    VEH -->|Teacher binding, user status| USER
    LEARN -->|Learning authority, roster, planning resources| SCHOOL
    LEARN -->|Lesson sources, allocations, assessment appointments| SCHED
    DOC -->|Document authority| SCHOOL
    DOC -->|Profile fields| USER
    DOC -->|Evidence and owner decisions| LEARN
    NOTIF -->|Recipients, school| SCHOOL
    NOTIF -->|Lesson and assessment sources| SCHED & LEARN
    NOTIF -->|Notification binding| USER
    NOTIF -->|Verified e-mail| AUTH
    SCHOOL & USER & SCHED & VEH & LEARN -.->|Publish domain events| SB
    SB -.->|Filtered subscriptions| SCHOOL & SCHED & LEARN & DOC & NOTIF
```

[Back to architecture overview](../../README.md)

The edges follow the HTTP clients in each service (`Integrations/`), checked on 2026-12-03. Vehicle Management publishes to `vairas-vehicle`, which has no consumer yet; the other four topics have two consumer subscriptions each (the local emulator adds one audit subscription per topic). JWT signature checks use cached issuer keys; session admission checks are explicit HTTP calls. No remote write occurs inside a profile transaction.
