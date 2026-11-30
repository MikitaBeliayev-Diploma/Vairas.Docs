# HTTP API reference

One page per contract, generated from the published OpenAPI documents by `tools/publish_openapi.py` — do not edit by hand.
Every operation lists its parameters, a request example, response examples and the statuses it can answer.

| Contract | Operations |
|---|---:|
| [authentication](authentication.md) | 13 |
| [chat](chat.md) | 14 |
| [document-management](document-management.md) | 28 |
| [learning-tracking](learning-tracking.md) | 45 |
| [notifications](notifications.md) | 7 |
| [operations](operations.md) | 2 |
| [scheduling](scheduling.md) | 49 |
| [scheduling-internal](scheduling-internal.md) | 12 |
| [school-management](school-management.md) | 50 |
| [user-management](user-management.md) | 14 |
| [user-management-dependencies](user-management-dependencies.md) | 3 |
| [vehicle-management](vehicle-management.md) | 11 |

233 operations in the service contracts and the shared probes; `scheduling-internal` repeats the internal part of `scheduling`, and `user-management-dependencies` is a consumer view of operations owned by other services.
