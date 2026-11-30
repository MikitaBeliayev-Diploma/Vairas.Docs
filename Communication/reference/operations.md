# Vairas operational probes

Shared health contract implemented by all eleven services. Readiness checks local prerequisites, not remote Auth/School/Chat or broker admission. Probe ingress is restricted by deployment policy.

Generated from `Communication/Api/operations.openapi.yaml` by `tools/publish_openapi.py`; do not edit by hand. 2 operations.

Server: `https://localhost:7001` — User Management in the local stack. Every service, the Gateway and the MCP Server expose the same two probes on their own origin (ports 7000–7900).

## Operations

| Method | Path | Operation | Summary |
|---|---|---|---|
| GET | `/health/live` | [getLiveness](#getliveness) | Process liveness |
| GET | `/health/ready` | [getReadiness](#getreadiness) | Local prerequisite readiness |

## operations

### getLiveness

`GET /health/live`

Process liveness

Anonymous process liveness at the application layer. No user, school or network dependency checks are performed. Deployment may restrict probe ingress. Implemented for User Management; proposed for other containers.

Statuses: `200`, `503`

### getReadiness

`GET /health/ready`

Local prerequisite readiness

Anonymous local prerequisite readiness at the application layer. User Management checks its owned database tables; this does not establish remote-provider or broker health. No user or school authorization is required. Deployment may restrict probe ingress.

Statuses: `200`, `503`
