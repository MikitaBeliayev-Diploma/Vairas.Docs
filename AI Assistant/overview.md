# Vairas assistant — overview

## Purpose

Vairas is a platform for driving schools: scheduling of practical and theory lessons, training records, readiness and
assessments, documents. The **AI assistant** is a conversational entry point to the same data. It lets a person ask in
natural language instead of navigating pages, and lets a school administrator prepare routine lesson changes in one
sentence — while every change still needs an explicit human confirmation.

It implements the business-analysis stories about the conversational channel (US-018 read schedule and progress through
the assistant, US-019 create and reschedule lessons through MCP with confirmation, US-020 audit of assistant actions).

## What it can do

| Role | Capabilities |
|---|---|
| Learner | list own lessons for a period; list own enrollments; read own training progress (completed vs required amounts) |
| Instructor | list the lessons they teach; read enrollments and progress of learners in their assigned groups |
| Administrator | everything above for the whole school; find free slots; **prepare** a booking or a move of a practical or theory lesson; read the assistant audit |
| Everyone | answers in English, Lithuanian or Russian (language of the message); refuses out-of-scope, unsafe or unauthorised requests |

## How a request is handled

1. The person writes on the **AI Assistance** page; the message goes through the Gateway to the Chat Backend.
2. The Chat Backend sends the versioned system prompt, recent user messages and **seven tools** to the model.
3. The model calls tools; each call goes through the **MCP Server** with a token delegated for exactly this user,
   session, school and tool. The owning service (Scheduling, School Management, Learning Tracking) authorises the call as
   if the person called it from the web UI.
4. Read results are turned into an answer. A change becomes a **preview** — nothing is reserved or written.
5. The person ticks the confirmation box on the preview card. Only then the Chat Backend executes exactly that preview;
   the owning service checks rules and availability again at that moment.
6. Every run, tool call, preview, confirmation and outcome is stored and visible in the school audit.

## Design principles

- **The model never writes.** It has no write tool and no database access (see [architecture](architecture.md)).
- **Server-side guarantees over prompt wording.** Permissions, limits and confirmation are enforced by code; the prompt
  only shapes behaviour ([prompt engineering §6](prompt-engineering.md#6-what-the-prompt-guarantees-and-what-the-server-guarantees)).
- **Fresh facts.** Facts are read from owner services on every run; old answers are not replayed as facts.
- **Transparency.** The UI says it is an AI system, answers may be incomplete, and the normal pages remain available.

See also: [user guide](user-guide.md) · [limitations](limitations.md) · [API](api.md).
