# App Architecture

## Key Integration Points

| Concern | Approach |
|---|---|
| Chore data | Firebase Firestore (real-time sync across devices) |
| Calendar data | Google Calendar API (read-only display of existing family calendar) |
| Auth | Firebase Auth — individual family member accounts linked to a family group |

---

## Flutter Packages

### Data / Backend

| Package | Purpose |
|---|---|
| `firebase_core` | Firebase initialisation |
| `cloud_firestore` | Shared real-time data across family devices |
| `firebase_auth` | Family member login |

### UI / Calendar

| Package | Purpose |
|---|---|
| `googleapis` | Google Calendar API access |
| `google_sign_in` | OAuth for Google account (calendar read access) |
| `flutter_slidable` | Swipe-to-complete on chore list items |

### State Management

| Package | Purpose |
|---|---|
| `riverpod` | Cleaner than Provider; works well with Firestore streams |

### Notifications

| Package | Purpose |
|---|---|
| `flutter_local_notifications` | Chore reminders |
| `firebase_messaging` | Push notifications from other family members' actions |

### Navigation

| Package | Purpose |
|---|---|
| `go_router` | Declarative routing, works well with Riverpod |

---

## Project Structure

```
lib/
├── main.dart
├── app/
│   └── router.dart
├── features/
│   ├── calendar/
│   ├── chores/
│   └── family/              # user profiles, family group
├── shared/
│   ├── models/
│   ├── repositories/
│   └── widgets/
└── firebase_options.dart
```

Feature-first structure keeps AI agent context tight — point an agent at a specific feature folder with a clear, bounded scope.

---

## Open Design Decisions

These need to be settled before data modelling begins:

- **Auth model** — one shared family account, or individual accounts linked to a family group?
- **Chore assignment** — assigned to specific people, or a pool anyone can claim?
- **Recurring chores** — do tasks repeat on a schedule (weekly bins, daily dishes)?
- **Notifications** — reminders only, or also an activity feed ("Alex completed dishes")?
