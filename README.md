# Thought Leadership ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â Flutter mobile app

A Flutter (BLoC) mobile client for the enterprise Thought Leadership platform:
**Discover ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ Think ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ Challenge ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ Conquer ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ Amplify**.

The app talks to the Python/FastAPI backend in `../backend` through a live
Cloudflare tunnel URL:

```
https://isle-range-twice-term.trycloudflare.com
```

> The tunnel URL is ephemeral. If the backend is restarted, run
> `backend/start.ps1 -UpdateFrontend`; it refreshes `tunnel.json` (and this
> README/app default) to the new URL.
>
> **Automatic discovery:** on startup the app reads `tunnel.json` through the
> GitHub Contents API (with the raw file as fallback) and
> switches to the advertised API URL. A rotated tunnel therefore needs only a
> commit + push of that JSON Ã¢â‚¬â€ no app rebuild. Offline, it falls back to the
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

- **Auth** ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â persisted bearer session, persona switching, editable API base URL.
- **Home** ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â portfolio hero, lifecycle counts, KPIs, funnel, attention queue,
  highest-potential ideas, benefit maturity.
- **Problem Bank / Explore Ideas / POC Workspace** ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â search, dynamic filters,
  sorting, pagination, pull-to-refresh and create/edit flows.
- **All 30 modules** through **More**, driven by the backend field catalogue:
  problems, ideas, canvases, AI coach sessions, similarity reviews, SME
  evaluations, readiness, POCs, experiments, architecture, risks, dependencies,
  decisions, metrics, benefits, stories, accelerators, agents, collaboration,
  notifications, workflow admin, master data, access, AI governance and audit.
- **Dynamic forms** render 368 specification fields with the right control type
  (text, long text, select, multi-select chips, person, lookup, dates, ratings,
  currency, percentages, booleans, file references).
- **AI Idea Coach** ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â deterministic simulated suggestions with accept / reject,
  save session, and create an idea draft.
- **Similar Ideas** ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â advisory similarity scores with link / collaborate /
  not-related decisions.
- **Search & Ask** ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â grounded portfolio answers with source links.
- **Leadership Insights** ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â funnel, conversions, business-unit distribution,
  benefit maturity, cycle-time measures and leadership exceptions.
- **Notifications** ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â unread/action-required filters, mark read/all, deep links.
- **My Workspace / Profile** ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â personal actions, owned ideas and POCs, profile
  editing.
- **Workflow actions** ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â move records through lifecycle stages with audit trail
  (every transition is recorded by the API).
- **Admin** ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â reset demo data, change API endpoint, sign out.

## Architecture

```
lib/
  main.dart / app.dart          App bootstrap, AuthGate
  core/
    config/app_config.dart      API base URL + demo credentials
    theme/app_theme.dart        Material 3 design system
    network/api_client.dart     Dio client, bearer auth, error mapping
    models/models.dart          User, FieldSpec, CollectionMeta, RecordModelÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¦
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
  --dart-define=API_BASE_URL=https://isle-range-twice-term.trycloudflare.com
```

Android emulator note: if you run the backend locally instead of through the
tunnel, use `http://10.0.2.2:8000` as the base URL. Keep the tunnel URL for
physical devices.

```bash
flutter analyze     # 0 issues
flutter test        # domain helper tests
flutter build apk --release \
  --dart-define=API_BASE_URL=https://isle-range-twice-term.trycloudflare.com
```

## API surface used

`POST /api/auth/login`, `GET/PATCH /api/auth/me`, `GET /api/meta/*`,
`GET/POST/PATCH/DELETE /api/records/{collection}`, transitions, comments,
activity, related records, `/api/home`, `/api/insights`, `/api/workspace`,
`/api/notifications`, `/api/search`, `/api/ask`, `/api/ai/coach`,
`/api/ideas/{id}/similar` and `/api/ideas/{id}/similarity-decision`.

Full backend documentation: `https://isle-range-twice-term.trycloudflare.com/docs`  

Complete API reference: [API.md](API.md). Machine-readable summary: [api_endpoints.csv](api_endpoints.csv).

Five-column request/response table (31 endpoints, captured live): [API_DOCUMENTATION.html](API_DOCUMENTATION.html) Ã‚Â· [CSV](API_DOCUMENTATION.csv).

Rendered live from the backend: **https://isle-range-twice-term.trycloudflare.com/api-documentation** (CSV: `/api-documentation.csv`).

## Notes

- This is a demo environment: authentication accepts any password for known
  demo emails, and data is stored in a local SQLite database on the backend.
- AI output is simulated and labelled; every suggestion requires human review.
- Estimated, measured, validated and realized benefits remain visually distinct.





