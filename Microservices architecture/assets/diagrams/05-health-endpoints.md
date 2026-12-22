# Service Health and Readiness

Liveness and readiness endpoints for all eight services, the API Gateway and the MCP adapter. The deployment script on the Azure VM and the local launcher wait for `/health/ready` of every service; no orchestrator probes the containers continuously.

## Diagram

```mermaid
flowchart TB
    P["Deployment script on the Azure VM, local launcher<br/>wait for /health/ready of every service"]
    subgraph EDGE["Edge and interface containers"]
        GW["YARP Gateway / BFF<br/>GET /health/live<br/>GET /health/ready"]
        MCP["MCP Adapter<br/>GET /health/live<br/>GET /health/ready"]
    end
    subgraph BUSINESS["Business service containers"]
        SCHOOL["School Management<br/>GET /health/live<br/>GET /health/ready"]
        USER["User Management<br/>GET /health/live<br/>GET /health/ready"]
        SCHED["Scheduling<br/>GET /health/live<br/>GET /health/ready"]
        VEH["Vehicle Management<br/>GET /health/live<br/>GET /health/ready"]
        LEARN["Learning Tracking<br/>GET /health/live<br/>GET /health/ready"]
        DOC["Document Management<br/>GET /health/live<br/>GET /health/ready"]
    end
    subgraph SUPPORT["Supporting service containers"]
        AUTH["Authentication<br/>GET /health/live<br/>GET /health/ready"]
        NOTIF["Notifications<br/>GET /health/live<br/>GET /health/ready"]
    end
    P --> GW & MCP
    P --> SCHOOL & USER & SCHED & VEH & LEARN & DOC
    P --> AUTH & NOTIF
    DB[("Service-owned PostgreSQL")]
    CONFIG["Local configuration / startup state"]
    SCHED -.->|Readiness: own DB| DB
    VEH -.->|Readiness: own DB| DB
    AUTH -.->|Readiness: own DB| DB
    GW -.->|Readiness: local routing / auth config| CONFIG
    NOTE["Liveness: process responsive (no network dependency).<br/>Readiness: critical local prerequisites; do not turn transient email or broker failure into restarts."]
    NOTE -.-> P
```

## Design rules

Every independently deployed API service exposes **both**:

| Endpoint | Intended purpose | Expected behaviour |
|---|---|---|
| `GET /health/live` | Liveness | `200` while process can respond; `503` if its core execution is stuck. Do **not** query Service Bus, email or remote services for this probe. |
| `GET /health/ready` | Readiness | `200` when process is ready for its role; `503` when critical local prerequisites are not satisfied, for example unavailable owned DB on a service that needs it for writes. |

The same two paths apply to **Authentication, User Management, School Management, Scheduling, Vehicle Management, Learning Tracking, Document Management and Notifications**, plus YARP Gateway and MCP adapter. The deployment script on the Azure VM and the local launcher check `/health/ready` of each service on its own port, not at a shared gateway endpoint. Docker Compose restarts a container only when its process exits (`restart: unless-stopped`); nothing probes liveness continuously.

For workers (e.g., notification worker or outbox dispatcher), readiness checks must reflect whether the worker can accept/process work, and operational metrics separately track stalled backlog. Avoid permanently restarting applications just because external email or broker is transiently unavailable. All eleven services answered `/health/ready` as Healthy on the deployed environment on 2026-12-04 (`Infrastructure/DEPLOYMENT.md`).

[Back to architecture overview](../../README.md)
