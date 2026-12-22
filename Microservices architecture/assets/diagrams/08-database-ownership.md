# Database Ownership

Nine independently owned PostgreSQL databases (eight business services and the Chat Backend) and service credentials on one PostgreSQL Flexible Server (`psql-vairas-pl` in the Azure deployment). Each service has its own roles: `<prefix>_migration` owns the schema, `<prefix>_runtime` is what the service runs with, and some services add a worker, outbox or delivery role; Scheduling adds `v_scheduling_reservation_authority` for the cross-school availability read and Chat adds `vairas_chat_operator`. Services access only their own databases; cross-service identifiers are logical references without cross-database foreign keys.

## Diagram

```mermaid
flowchart TB
    subgraph PG["Azure Database for PostgreSQL Flexible Server"]
        UDB[("User DB")]
        SDB[("School DB")]
        BDB[("Scheduling DB")]
        VDB[("Vehicle DB")]
        LDB[("Learning DB")]
        DDB[("Document DB")]
        ADB[("Authentication DB")]
        NDB[("Notifications DB")]
        CDB[("Chat DB")]
    end
    U["User Management"] -->|v_user_management_runtime| UDB
    SM["School Management"] -->|v_school_management_runtime| SDB
    S["Scheduling"] -->|v_scheduling_runtime| BDB
    V["Vehicle Management"] -->|v_vehicle_management_runtime| VDB
    L["Learning Tracking"] -->|v_learning_tracking_runtime| LDB
    D["Document Management"] -->|v_document_management_runtime| DDB
    A["Authentication"] -->|v_authentication_runtime| ADB
    N["Notifications"] -->|v_notifications_runtime| NDB
    C["Chat Backend"] -->|vairas_chat_runtime| CDB
    NOTE["No access to another service DB<br/>Cross-service IDs are logical only"]
    NOTE -.-> PG
```

[Back to architecture overview](../../README.md)
