# Frontend architecture

The authoritative application is `Frontend` (moved from `Vairas-Frontend-Tests-Improved/Frontend` on 2026-11-25 at the owner's request). It is an Angular 21 SPA using standalone components, lazy feature routes, Signals/computed state, RxJS and typed reactive forms. PrimeNG uses its standard Aura preset; Tailwind and the existing CSS files provide layout and responsive spacing. There is no custom PrimeNG preset or new design-token layer.

## Components and request flow

```mermaid
flowchart LR
  Browser --> Router[Lazy routes and guards]
  Router --> Shell[School/enrollment shell]
  Shell --> Features[Feature pages and forms]
  Features --> Signals[Feature Signals and computed state]
  Features --> API[Typed API clients]
  API --> Client[ApiClient / HttpClient]
  Client --> Interceptor[JWT / correlation / refresh / safe errors]
  Interceptor -->|HTTPS JSON| Gateway[API Gateway]
  Session[SessionStore] --> Shell
  Session --> Interceptor
```

`core/session.ts` owns identity, refresh and workspace discovery; backend School roles become UI roles only after authorized workspace discovery. Instructor profile existence alone grants no school permission or Assessor authority. Routes and hidden controls improve navigation; backend authorization remains authoritative.

Access tokens remain in memory. Only the rotating refresh token, session ID and selected school/enrollment survive a reload in per-tab sessionStorage. Restoration rotates the refresh token. Logout/reset clears session/context and cancels pending work. Theme preference is stored separately in localStorage; no authoritative business registry is stored in browser storage.

Feature `Resource` objects track a generation and DestroyRef; late completions after a reload or component destruction cannot replace current state. ApiClient/context cancellation and feature resets protect school/enrollment transitions. Session/context regression tests exercise stale responses; a cancelled response is not a successful mutation. The backend remains responsible for tenant predicates and data minimization.

## Features and forms

Feature folders cover login, dashboard, school administration, invitations/enrollments, programme versions, vehicles, scheduling/planning, practical/theory records, progress/assessments, documents, the assistant audit and assistant conversations. Notifications are e-mail only and have no page. Typed domain models and service clients encode actual Gateway contracts.

Reactive forms validate required fields, selected authorized resources, intervals and revision identities. Mutations prevent duplicate submissions and retain operation identities until the outcome is resolved. Pending/ReconciliationPending is distinct from completed success; a timeout after possible commit requires authoritative recovery rather than a new unrelated operation.

Enrollment configuration checks School's association and Learning's pinned programme. Assessment review sends the exact server invalidation timestamp. Practical credit and readiness are displayed from Learning responses; the client does not independently award credit or approve eligibility. Programme versions are discovered from the backend; an already-loaded programme catalogue is reused to avoid duplicate reads.

## UI, accessibility and errors

Aura supplies light/dark component styles; ThemeStore restores the user's preference. The layout switches at 640, 900, 1200 and 1600 px (`styles/responsive.css`); representative browser checks use 1440x900, 768x1024 and 390x844. The mobile menu is closed after successful navigation. Mobile header metadata no longer forces horizontal overflow. A keyboard skip link explicitly focuses the main region; it does not rely on the base-URL fragment behavior of a routed SPA.

Global feedback contains safe client text, machine codes and correlation references where appropriate. Successful navigation clears obsolete page messages. HTTP 401 may trigger the controlled refresh path; 403 does not elevate permissions, 404 does not disclose foreign records, 409 requires reload/review, and 202 never implies completion. Unexpected failures retain explicit error/loading/empty states.

## Assistant and testing

The UI shows an advisory server preview before a confirmed lesson action. The confirmation checkbox binds the reviewed exact preview; Chat/MCP/owner services validate session, tenant, expiry, payload, replay and current rules. The UI waits for the authoritative execution result. Real-model behavior is distinct from deterministic local model-double integration evidence.

Vitest unit/component/HTTP tests run through official Angular tooling with the official V8 provider and a 70% line threshold. Executable files without tests remain in coverage. Playwright uses accessible locators and the real Gateway for live acceptance; public theme tests are separately identified. Automated checks do not constitute a formal WCAG conformance audit.

## Why this stack

| Choice | Alternatives considered | Reason |
|---|---|---|
| **Angular 21** (standalone components, lazy routes) | React, Vue | The application is form-heavy and role-driven. Typed reactive forms, route guards, an HTTP interceptor chain and dependency injection are part of the framework, so validation, access rules and error handling are written once and tested without assembling libraries. React and Vue would need a router, a form library and a data layer chosen and kept compatible separately. |
| **Signals and `computed`** for state, RxJS only at the HTTP edge | NgRx, another global store | State is per page and derived from the server: a list, the selected item, a busy flag. Signals express that directly and re-render only what changed. A store with actions and reducers would add ceremony without shared client state to justify it. The one cross-page state, the session and the selected school, lives in two injectable stores (`SessionStore`, `WorkspaceStore`). |
| **PrimeNG with the standard Aura preset** | Angular Material, a custom component set | The screens need data tables, dialogs, date pickers and form controls with keyboard support and a light and a dark theme out of the box. The stock preset keeps the look consistent and removes a custom design-token layer to maintain. |
| **Tailwind 4** for layout and spacing | hand-written CSS only, CSS-in-JS | Utility classes cover grid, spacing and breakpoints next to the markup; component look stays with PrimeNG. Responsive rules that need media queries are in `styles/responsive.css`. |
| **Angular application builder (esbuild)** | Webpack | It is the framework's default bundler: fast incremental builds, code splitting per lazy route, no separate configuration to own. |
| **Vitest** for unit and component tests | Karma with Jasmine, Jest | Runs in Node without a browser, starts fast, has coverage built in (V8) and is supported by the Angular builder; the 70 % line threshold is enforced in `angular.json`. |
| **Playwright (core) under `node --test`** for end-to-end tests | Cypress | The tests drive the real application against the real local backend through the gateway, in three viewport sizes; the Node test runner keeps the dependency set small. |
| **A thin typed API layer** (`domain/api`, one client per service) | generated clients | Eleven small clients mirror the service contracts and keep idempotency keys, school scope and error parsing in one place (`core/api-client.ts`, `core/http.ts`). Generated clients would not know these conventions. |

What the choice costs: Angular has a steeper learning curve and a larger baseline bundle than a minimal React setup, and PrimeNG's stock look limits visual customisation. Both were accepted for a back-office application whose value is in correct workflows rather than in a distinctive look.
