# Service Communications

Inter-service HTTPS/REST calls and asynchronous domain events delivered through Azure Service Bus. Solid arrows denote synchronous calls; dashed arrows denote event publication or consumption.

## Diagram

```mermaid
flowchart TB
    CHAT["Chat Backend"]
    MODEL["Azure OpenAI deployment"]
    MCP["Vairas MCP Server<br/>Tool allowlist and auth context"]
    GW["YARP Gateway<br/>/api routes"]
    subgraph CORE["Service-to-service HTTPS / REST"]
        SCHOOL["School Management"]
        USER["User Management"]
        AUTH["Authentication"]
        SCHED["Scheduling"]
        VEH["Vehicle Management"]
        LEARN["Learning Tracking"]
        DOC["Document Management"]
        NOTIF["Notifications"]
    end
    SB{{"Azure Service Bus<br/>5 topics / 10 subscriptions"}}
    CHAT <-->|Model inference| MODEL
    CHAT -->|MCP tools, delegated user token| MCP
    MCP -->|Business REST via gateway; principal and school scope| GW
    GW -->|Authorized API routing| SCHOOL & USER & AUTH & SCHED & VEH & LEARN & DOC & NOTIF
    USER -->|JWKS, workload tokens, current session validation| AUTH
    USER -->|Invitation and bootstrap authority validation| SCHOOL
    SCHED -->|Was this exact lesson action confirmed?| CHAT
    SCHOOL -->|Profile existence| USER
    SCHED -->|Enrollment permission| SCHOOL
    SCHED -->|Vehicle eligibility| VEH
    VEH -->|Deactivation Saga block / release| SCHED
    LEARN -->|Enrollment validation| SCHOOL
    DOC -->|Contract / enrollment| SCHOOL
    DOC -->|Profile fields| USER
    DOC -->|Confirmed training facts| LEARN
    NOTIF -->|Recipient contacts| USER
    SCHOOL & USER & SCHED & VEH & LEARN -.->|Publish domain events| SB
    SB -.->|Filtered subscriptions| SCHOOL & SCHED & LEARN & DOC & NOTIF
```

[Back to architecture overview](../../README.md)

The User Management HTTP clients implement the three added dependency contracts. Authentication, School and Chat providers remain separate implementation requirements. JWT signature checks use cached issuer keys; session admission checks are explicit HTTP calls. No remote write occurs inside a profile transaction.
