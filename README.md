# Thought Leadership — Flutter mobile app

A Flutter (BLoC) mobile client for the enterprise Thought Leadership platform:
**Discover → Think → Challenge → Conquer → Amplify**.

The app talks to the Python/FastAPI backend in `../backend` through a live
Cloudflare tunnel URL:

```
https://wilderness-enquiries-misc-absolute.trycloudflare.com
```

> The tunnel URL is ephemeral. If the backend is restarted, run
> `backend/tunnel.ps1` again and update the URL on the app's sign-in screen
> (or rebuild with `--dart-define=API_BASE_URL=...`).

## Demo sign-in

| Field | Value |
| --- | --- |
| Email | `priya.raman@northstar.example` |
| Password | any non-empty value (`demo1234` is prefilled) |
| Server | the tunnel URL above |

Other demo personas are available from the sign-in screen (Arjun Mehta, Sara
Khan, Tom Becker).

## Features

- **Auth** — persisted bearer session, persona switching, editable API base URL.
- **Home** — portfolio hero, lifecycle counts, KPIs, funnel, attention queue,
  highest-potential ideas, benefit maturity.
- **Problem Bank / Explore Ideas / POC Workspace** — search, dynamic filters,
  sorting, pagination, pull-to-refresh and create/edit flows.
- **All 30 modules** through **More**, driven by the backend field catalogue:
  problems, ideas, canvases, AI coach sessions, similarity reviews, SME
  evaluations, readiness, POCs, experiments, architecture, risks, dependencies,
  decisions, metrics, benefits, stories, accelerators, agents, collaboration,
  notifications, workflow admin, master data, access, AI governance and audit.
- **Dynamic forms** render 368 specification fields with the right control type
  (text, long text, select, multi-select chips, person, lookup, dates, ratings,
  currency, percentages, booleans, file references).
- **AI Idea Coach** — deterministic simulated suggestions with accept / reject,
  save session, and create an idea draft.
- **Similar Ideas** — advisory similarity scores with link / collaborate /
  not-related decisions.
- **Search & Ask** — grounded portfolio answers with source links.
- **Leadership Insights** — funnel, conversions, business-unit distribution,
  benefit maturity, cycle-time measures and leadership exceptions.
- **Notifications** — unread/action-required filters, mark read/all, deep links.
- **My Workspace / Profile** — personal actions, owned ideas and POCs, profile
  editing.
- **Workflow actions** — move records through lifecycle stages with audit trail
  (every transition is recorded by the API).
- **Admin** — reset demo data, change API endpoint, sign out.

## Architecture

```
lib/
  main.dart / app.dart          App bootstrap, AuthGate
  core/
    config/app_config.dart      API base URL + demo credentials
    theme/app_theme.dart        Material 3 design system
    network/api_client.dart     Dio client, bearer auth, error mapping
    models/models.dart          User, FieldSpec, CollectionMeta, RecordModel…
    repositories/               Typed API repository
    utils/formatters.dart       Status tones, dates, field formatting
  features/
    auth/                       AuthBloc + login
    home/                       HomeBloc + dashboard
    records/                    RecordsBloc, RecordDetailBloc, dynamic forms
    coach/                      CoachBloc + AI coaching
    similar/                    SimilarBloc + advisory duplicate review
    insights/                   InsightsBloc + leadership dashboard
    workspace/                  WorkspaceBloc + personal view
    notifications/              NotificationsBloc
    search/                     SearchBloc + grounded answers
    profile/                    Profile + editing
    more/                       Full module directory & settings
    shell/                      Bottom navigation shell
  shared/
    navigation.dart             Typed navigation helpers
    widgets/                    Reusable app scaffold, cards, chips, charts
```

State management is **flutter_bloc** (Bloc + Cubit-free explicit events/states).
Networking is **dio**. Session/base URL persistence uses **shared_preferences**.

## Run

```bash
flutter pub get
flutter run \
  --dart-define=API_BASE_URL=https://wilderness-enquiries-misc-absolute.trycloudflare.com
```

Android emulator note: if you run the backend locally instead of through the
tunnel, use `http://10.0.2.2:8000` as the base URL. Keep the tunnel URL for
physical devices.

```bash
flutter analyze     # 0 issues
flutter test        # domain helper tests
flutter build apk --release \
  --dart-define=API_BASE_URL=https://wilderness-enquiries-misc-absolute.trycloudflare.com
```

## API surface used

`POST /api/auth/login`, `GET/PATCH /api/auth/me`, `GET /api/meta/*`,
`GET/POST/PATCH/DELETE /api/records/{collection}`, transitions, comments,
activity, related records, `/api/home`, `/api/insights`, `/api/workspace`,
`/api/notifications`, `/api/search`, `/api/ask`, `/api/ai/coach`,
`/api/ideas/{id}/similar` and `/api/ideas/{id}/similarity-decision`.

Full backend documentation: `https://wilderness-enquiries-misc-absolute.trycloudflare.com/docs`.

## Notes

- This is a demo environment: authentication accepts any password for known
  demo emails, and data is stored in a local SQLite database on the backend.
- AI output is simulated and labelled; every suggestion requires human review.
- Estimated, measured, validated and realized benefits remain visually distinct.
