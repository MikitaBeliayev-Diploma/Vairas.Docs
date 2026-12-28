# Vairas assistant — user guide

The assistant is the **AI Assistance** page of the web application. It is an AI system: answers are generated and can be
incomplete, so anything important is shown again on a confirmation card or on the normal pages.

## What you can ask

| You are | You can ask the assistant to |
|---|---|
| Learner | show your lessons for a period; show your enrollments; show your training progress |
| Instructor | show the lessons you teach |
| Administrator | everything above for yourself; show the whole school's lessons for a period; find free slots; **prepare** a booking or a move of a practical or a theory lesson |

You can write in English, Lithuanian or Russian; the assistant answers in the language of your message.

Answers are shown with formatting: lists, tables, bold text and code are rendered from the markdown the model writes.
HTML and images in an answer are not rendered.

Examples: "What lessons do I have this week?", "Show my progress", "Find a free 45-minute slot on Friday for …",
"Move tomorrow's lesson of … to 15:00 because the learner asked".

## How a change is made

The assistant never changes anything by itself.

1. You ask for a booking or a move. If something is missing (time, instructor, vehicle, reason) the assistant asks.
2. The assistant prepares a **preview**. A card titled *Your confirmation is required* appears with the exact school,
   learner or group, instructor, vehicle and times.
3. You tick the confirmation box and press **Confirm**. Only then is the change sent, and availability and rules are
   checked again at that moment.
4. The card shows the outcome: committed, or the reason it could not be done.

A preview reserves nothing and expires after 5 minutes. If the schedule changed in the meantime, the confirmation is
refused and you request a new preview.

Every prepared change is recorded for the school: who asked, when, who confirmed and how it ended. Administrators see
this under **Administration → Reviews & audit**.

## What the assistant does not do

- It does not cancel lessons — use the **Schedule** page.
- It does not show other people's lessons, progress or contact details.
- It does not record attendance, driving facts or assessment results.
- It does not give legal advice and does not decide whether a learner is ready for an exam.
- It does not remember facts between requests: every answer is read again from the services.

## Limits

| Limit | Value |
|---|---|
| Message length | 2000 characters (the server itself accepts up to 16 384 bytes) |
| Messages | 20 per minute per user |
| Period for reading lessons | up to 31 days per question |
| Lessons in one answer | up to 50 |
| Actions per message | up to 4 look-ups and 1 prepared change |
| Lifetime of a preview | 5 minutes |
| Time to answer | up to 60 seconds; after that the request ends with an error and nothing is changed |

## If something goes wrong

| What you see | What it means |
|---|---|
| "The assistant could not complete the request. No success has been confirmed." | The request failed; nothing was changed. Try again or use the normal page. |
| "This preview can no longer be confirmed. Request a new one." | The preview expired or the schedule changed. |
| The information is "not available" | You do not have access to it, or it does not exist; the assistant does not say which. |
