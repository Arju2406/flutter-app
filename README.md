# Thought Leadership ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Flutter mobile app

A Flutter (BLoC) mobile client for the enterprise Thought Leadership platform:
**Discover ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ Think ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ Challenge ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ Conquer ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ Amplify**.

The app talks to the Python/FastAPI backend in `../backend` through a live
Cloudflare tunnel URL:

```
https://penalties-timing-down-bruce.trycloudflare.com
```

> The tunnel URL is ephemeral. If the backend is restarted, run
> `backend/start.ps1 -UpdateFrontend`; it refreshes `tunnel.json` (and this
> README/app default) to the new URL.
>
> **Automatic discovery:** on startup the app reads `tunnel.json` through the
> GitHub Contents API (with the raw file as fallback) and
> switches to the advertised API URL. A rotated tunnel therefore needs only a
> commit + push of that JSON ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â no app rebuild. Offline, it falls back to the
> last saved URL. You can also edit the URL on the sign-in screen at any time.

## Demo sign-in

| Field | Value |
| --- | --- |
| Email | `priya.raman@northstar.example` |
| Password | any non-empty value (`demo1234` is prefilled) |
| Server | the tunnel URL above |

Other demo personas are available from the sign-in screen (Arjun Mehta, Sara
Khan, Tom Becker).

## Features

- **Auth** ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â persisted bearer session, persona switching, editable API base URL.
- **Home** ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â portfolio hero, lifecycle counts, KPIs, funnel, attention queue,
  highest-potential ideas, benefit maturity.
- **Problem Bank / Explore Ideas / POC Workspace** ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â search, dynamic filters,
  sorting, pagination, pull-to-refresh and create/edit flows.
- **All 30 modules** through **More**, driven by the backend field catalogue:
  problems, ideas, canvases, AI coach sessions, similarity reviews, SME
  evaluations, readiness, POCs, experiments, architecture, risks, dependencies,
  decisions, metrics, benefits, stories, accelerators, agents, collaboration,
  notifications, workflow admin, master data, access, AI governance and audit.
- **Dynamic forms** render 368 specification fields with the right control type
  (text, long text, select, multi-select chips, person, lookup, dates, ratings,
  currency, percentages, booleans, file references).
- **AI Idea Coach** ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â deterministic simulated suggestions with accept / reject,
  save session, and create an idea draft.
- **Similar Ideas** ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â advisory similarity scores with link / collaborate /
  not-related decisions.
- **Search & Ask** ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â grounded portfolio answers with source links.
- **Leadership Insights** ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â funnel, conversions, business-unit distribution,
  benefit maturity, cycle-time measures and leadership exceptions.
- **Notifications** ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â unread/action-required filters, mark read/all, deep links.
- **My Workspace / Profile** ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â personal actions, owned ideas and POCs, profile
  editing.
- **Workflow actions** ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â move records through lifecycle stages with audit trail
  (every transition is recorded by the API).
- **Admin** ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â reset demo data, change API endpoint, sign out.

## Architecture

```
lib/
  main.dart / app.dart          App bootstrap, AuthGate
  core/
    config/app_config.dart      API base URL + demo credentials
    theme/app_theme.dart        Material 3 design system
    network/api_client.dart     Dio client, bearer auth, error mapping
    models/models.dart          User, FieldSpec, CollectionMeta, RecordModelÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¦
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
  --dart-define=API_BASE_URL=https://penalties-timing-down-bruce.trycloudflare.com
```

Android emulator note: if you run the backend locally instead of through the
tunnel, use `http://10.0.2.2:8000` as the base URL. Keep the tunnel URL for
physical devices.

```bash
flutter analyze     # 0 issues
flutter test        # domain helper tests
flutter build apk --release \
  --dart-define=API_BASE_URL=https://penalties-timing-down-bruce.trycloudflare.com
```

## API surface used

`POST /api/auth/login`, `GET/PATCH /api/auth/me`, `GET /api/meta/*`,
`GET/POST/PATCH/DELETE /api/records/{collection}`, transitions, comments,
activity, related records, `/api/home`, `/api/insights`, `/api/workspace`,
`/api/notifications`, `/api/search`, `/api/ask`, `/api/ai/coach`,
`/api/ideas/{id}/similar` and `/api/ideas/{id}/similarity-decision`.

Full backend documentation: `https://penalties-timing-down-bruce.trycloudflare.com/docs`  

Complete API reference: [API.md](API.md). Machine-readable summary: [api_endpoints.csv](api_endpoints.csv).

Five-column request/response table (31 endpoints, captured live): [API_DOCUMENTATION.html](API_DOCUMENTATION.html) Ãƒâ€šÃ‚Â· [CSV](API_DOCUMENTATION.csv).

Rendered live from the backend: **https://penalties-timing-down-bruce.trycloudflare.com/api-documentation** (CSV: `/api-documentation.csv`).

## Notes

- This is a demo environment: authentication accepts any password for known
  demo emails, and data is stored in a local SQLite database on the backend.
- AI output is simulated and labelled; every suggestion requires human review.
- Estimated, measured, validated and realized benefits remain visually distinct.





