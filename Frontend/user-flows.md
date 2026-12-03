# User flows Vairas

## Навигация

```mermaid
flowchart TD
    Login[Sign in with school account] --> Overview[Overview]
    Overview --> Schedule[Schedule]
    Overview --> Assistant[AI Assistance]
    Overview --> Profile[Profile]
    Overview -->|Administrator| Planning[Schedule planning]
    Overview -->|Administrator or Instructor| Learners[Learners]
    Overview -->|Student| Training[My training]
    Learners --> Training
    Training --> Record[Practical record review]
    Training -->|Authorized staff| Readiness[Prerequisites and assessor decision]
    Overview -->|Administrator| Documents[Documents]
    Assistant --> Preview[Exact action preview]
    Preview --> Approval[Human confirmation]
    Approval --> Schedule
    Overview --> Switch[Switch authorized school]
    Switch --> Overview
```

Главная навигация сохраняется на всех рабочих экранах. На mobile sidebar открывается отдельной кнопкой и закрывается после выбора страницы. Student видит свои enrollments; Instructor — доступные назначения; Administrator — текущую школу. Запрещённый route открывает Forbidden, неизвестный — Not Found.

### Маршруты и доступ

Полный список страниц из `Frontend/src/app/app.routes.ts`. Доступ проверяют guard-ы маршрутов; сервер проверяет права независимо при каждом запросе.

| Маршрут | Страница | Кто видит |
|---|---|---|
| `/login`, `/challenge` | Вход, регистрация, подтверждение e-mail по ссылке из письма, восстановление пароля | без входа |
| `/onboarding` | Создание профиля после первого входа | любой вошедший |
| `/invitations` | Мои приглашения в школы: принять или отклонить | любой вошедший |
| `/profile` | Личные данные | любой вошедший |
| `/dashboard` | Обзор: ближайшие занятия и прогресс | участник выбранной школы |
| `/schedule` | Расписание: свои занятия; у администратора — все занятия школы, бронирование, перенос, отмена; преподаватель отмечает занятие проведённым и посещаемость теории; администратор и преподаватель исправляют фактический интервал | участник школы |
| `/planning` | Черновик, запрос, предложение и подтверждение расписания | Administrator |
| `/learners` | Ученики школы и переход к их обучению | Administrator, Instructor |
| `/training` | Моё обучение | участник школы; содержимое есть только у ученика |
| `/training/:enrollmentId` | Обучение одного зачисления: записи, прогресс, готовность, экзамены | ученик — своё; Administrator, Instructor — в своей школе |
| `/theory-lessons/:lessonId/attendance` | Отметка посещаемости теоретического занятия | Instructor |
| `/records/theory/:recordId` | Запись теоретического занятия | Administrator, Instructor |
| `/records/:recordId` | Запись практического занятия: подтверждение или спор | участник записи |
| `/documents` | Журнал, отчёт о завершении, публикация и скачивание | Administrator |
| `/assistant` | AI-ассистент и карточка подтверждения действия | участник школы |
| `/admin/school` | Школа, филиалы, группы | Administrator |
| `/admin/enrollments` | Зачисления и назначение в группу | Administrator |
| `/admin/people` | Участники школы и приглашения | Administrator |
| `/admin/vehicles` | Автомобили, категории, преподаватели, активация | Administrator |
| `/admin/programs` | Программы обучения и их версии | Administrator |
| `/admin/rules` | Правила расписания школы | Administrator с правом `SchoolRuleOwner` |
| `/admin/notifications` | Тексты уведомлений школы по видам событий и аудиториям (все, ученики, инструкторы); событие без своего текста использует стандартный. Список последних уведомлений с состоянием доставки, без текста и адреса | Administrator |
| `/admin/audit` | Обзоры после деактивации пользователей, приостановки по личности ученика (AC-087) и аудит действий ассистента с фильтром, подгрузкой более ранних записей и карточкой одной попытки | Administrator |
| `/forbidden`, прочее | «Нет доступа» и «Страница не найдена» | любой вошедший |

Страницы школы открываются только у пользователя с профилем и школой: иначе guard `workspaceReady` отправляет на `/onboarding`. Уведомления приходят по e-mail; отдельной страницы уведомлений нет.

## Сценарий 1: подготовить и подтвердить расписание

Цель Administrator — проверить состав proposal до резервирования ресурсов.

```mermaid
flowchart TD
    Inputs[Select enrollment, instructor, vehicle and time window] --> Draft[Save editable Draft Input Set]
    Draft --> Missing{Missing inputs?}
    Missing -->|yes| Inputs
    Missing -->|no| Submit[Submit immutable request revision]
    Submit --> Generate[Generate unconfirmed proposal]
    Generate --> Feasible{Feasible?}
    Feasible -->|no| Issues[Review safe infeasibility reasons]
    Issues --> Inputs
    Feasible -->|yes| Review[Review exact times and resources]
    Review --> Confirm[Explicit confirmation]
    Confirm --> Result{Commit outcome}
    Result -->|Committed| Schedule[View reserved lessons]
    Result -->|Conflict or stale| Recheck[Reload and prepare a new proposal]
    Result -->|Pending or unknown| Reconcile[Query the same operation identity]
    Reconcile --> Result
```

Сохранение draft позволяет вернуться к неполным данным. Submission фиксирует версию. Proposal не является booking. При conflict не показываются чужая школа или чужой календарь. При неопределённом commit новая операция блокируется до выяснения результата.

## Сценарий 2: подтвердить факты и пересчитать прогресс

Цель Instructor и Student — согласовать одну и ту же версию фактов обучения.

```mermaid
flowchart TD
    Lesson[Instructor records verified actual lesson completion] --> Facts[Create practical facts from current source snapshot]
    Facts --> Instructor[Instructor confirms current fact version]
    Instructor --> Student[Student reviews the exact facts]
    Student --> Choice{Response}
    Choice -->|Confirm same version| Credit[Authoritative progress includes teaching minutes]
    Choice -->|Dispute with reason| NoCredit[Disputed version gives no credit]
    NoCredit --> Correction[Instructor appends corrected facts]
    Credit -->|Correction needed| Correction
    Correction --> Fresh[Old confirmations no longer count]
    Fresh --> Instructor
    Credit --> Evaluate[Staff evaluates readiness prerequisites]
    Evaluate --> Ready{Prerequisites satisfied?}
    Ready -->|no| Block[Approval blocked; show outstanding requirements]
    Ready -->|yes| Decision[Authorized assessor records a decision]
```

Completed lesson, credited practical minutes и readiness — разные состояния. Teaching minutes не выводятся автоматически из planned interval. Instructor вводит факты; Student может оспорить их с причиной. При correction сохраняется история и нужна новая пара подтверждений.

## Сценарий 3: действие через AI Assistance

Цель Administrator — использовать разговорный запрос, сохраняя контроль над записью.

```mermaid
flowchart TD
    Message[Ask to book or reschedule] --> Scope[Verify current identity, role and school]
    Scope --> Preview[Prepare exact non-committing preview]
    Preview --> Review[Review school, learner, instructor, vehicle and interval]
    Review --> Choice{Human choice}
    Choice -->|Cancel| Stop[No mutation]
    Choice -->|Approve| Approval[Record exact authenticated approval]
    Approval --> Revalidate[Revalidate preview, expiry and availability]
    Revalidate --> Result{Outcome}
    Result -->|Committed| Success[Show committed result]
    Result -->|Expired or conflict| NewPreview[Request a fresh preview]
    Result -->|Unknown| Query[Reconcile the same operation]
```

The assistant uses the configured local Chat Backend. It never treats model text as authorization; writes require an exact backend preview and explicit approval. The local model test double is configured behind Chat Backend, outside the frontend runtime.


## Изменения 03.12

- Администратор видит имена людей своей школы: в зачислениях, людях и приглашениях, филиалах, автомобилях, расписании, аудите ассистента и уведомлениях. Источник — `GET /schools/{id}/people` (только действующий администратор). Инструктор и ученик по-прежнему видят короткие идентификаторы.
- Ученик, уже подтвердивший версию практической записи, не видит формы спора; вместо неё — подсказка обратиться в школу (AC-032, ответ сервера `CONFIRMATION_NOT_PENDING`).
- В расписании у практического занятия есть ссылка «Training record» на страницу обучения ученика: так её открывает и инструктор, проводивший занятие, но не ведущий группу ученика (AC-028, AC-059).
- «Save incomplete draft» в планировании сохраняет черновик и с неверным окном или периодом; проблемы перечисляются у черновика (AC-084).
- На странице обучения под готовностью к оценке показывается история решений по выбранной оценке: решение, время, причина, отметка «current» и, если решение потом снято, когда и почему (AC-064, `GET /student-trainings/{id}/readiness-decisions`).
- Перезагрузка страницы не выходит из системы, если шлюз временно отказал (429 из-за лимита запросов, 502/503): восстановление сессии повторяет запрос после указанного ожидания, и токен обновления сохраняется для следующей попытки.
