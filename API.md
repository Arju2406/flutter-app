# Thought Leadership API ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â Reference

**Version:** 1.0.0 ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· **Last verified:** 10 December 2026
**Type:** REST / JSON ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· **Backend:** FastAPI + SQLite
**Interactive docs:** `/docs` (Swagger UI) ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· `/redoc` ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· `/openapi.json`
**Five-column table (live responses):** `API_DOCUMENTATION.html` ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· `API_DOCUMENTATION.csv`
**Rendered live:** https://penalties-timing-down-bruce.trycloudflare.com/api-documentation ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· **CSV:** `/api-documentation.csv`
**Generator:** `generate_api_doc_table.py` (runs against an isolated demo database)

---

## 1. Base URLs

| Environment | Base URL | Notes |
| --- | --- | --- |
| Public tunnel (current) | `https://penalties-timing-down-bruce.trycloudflare.com` | Ephemeral Cloudflare quick tunnel |
| Local machine | `http://127.0.0.1:8000` | Uvicorn default |
| Android emulator ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ local | `http://10.0.2.2:8000` | Host loopback from emulator |
| URL discovery file | `https://raw.githubusercontent.com/Arju2406/flutter-app/main/tunnel.json` | `{ "base_url": "ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¦" }`; the Flutter app reads this on startup |

> The tunnel URL changes when `cloudflared` restarts. The mobile app auto-discovers
> the current URL from `tunnel.json`; the URL can also be edited on the sign-in
> screen or under **More ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ API server**.

**Content type:** `application/json` for every request and response body.
**Encoding:** UTF-8.

---

## 2. Authentication

All `/api/*` endpoints except `POST /api/auth/login`, `GET /api/auth/demo-users`
and the `/api/meta/*` catalogue require a bearer token. Health and root are public.

```http
Authorization: Bearer <token>
```

| Property | Value |
| --- | --- |
| Token type | HMAC-SHA256 signed, stateless |
| Token lifetime | 30 days |
| Login credentials | Any demo email from `/api/auth/demo-users`; any non-empty password |
| Demo account | `priya.raman@northstar.example` / `demo1234` |
| 401 response | `{ "detail": "Authentication required" }` or `{ "detail": "Invalid or expired token" }` |
| 403 response | `{ "detail": "Administrator role required" }` |

`Authorization` header is **not** required for:

- `GET /`, `GET /health`, `GET /api/health`
- `POST /api/auth/login`, `GET /api/auth/demo-users`
- `GET /api/meta/screens`, `GET /api/meta/collections`, `GET /api/meta/collections/{collection}`

---

## 3. Endpoint summary

| # | Name | Method & URL | Auth | Input | Response structure |
| --- | --- | --- | --- | --- | --- |
| 1 | Health | `GET /health` | Public | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | `{status, collections, modules}` |
| 2 | API health | `GET /api/health` | Public | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | `{status, collections, modules}` |
| 3 | Root | `GET /` | Public | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | `{name, version, docs, health, lifecycle[]}` |
| 4 | Login | `POST /api/auth/login` | Public | `{email, password}` | `{token, token_type, user{}}` |
| 5 | Demo users | `GET /api/auth/demo-users` | Public | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | `{users[{id,name,email,designation,business_unit,roles[]}], note}` |
| 6 | Current user | `GET /api/auth/me` | Bearer | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | `{user{}}` |
| 7 | Update profile | `PATCH /api/auth/me` | Bearer | Partial user profile fields | `{user{}}` |
| 8 | Screen catalogue | `GET /api/meta/screens` | Public | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | `{screens[{slug,label,collection,area,icon,view?,record_count}]}` |
| 9 | Collection list | `GET /api/meta/collections` | Public | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | `{collections[{key,label,area,icon,field_count,columns,status_field,read_only}]}` |
| 10 | Collection schema | `GET /api/meta/collections/{collection}` | Public | Path: collection key | `{collection{fields[],lookup_options{},statuses[],required[],ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¦}}` |
| 11 | List records | `GET /api/records/{collection}` | Bearer | Query: `q,limit,offset,sort,<field>=value` | `{items[],total,limit,offset,collection}` |
| 12 | Create record | `POST /api/records/{collection}` | Bearer | Record field map | `{record{}}` |
| 13 | Get record | `GET /api/records/{collection}/{id}` | Bearer | Path IDs | `{record{},related[],collection_meta{}}` |
| 14 | Update record | `PATCH /api/records/{collection}/{id}` | Bearer | Partial field map | `{record{}}` |
| 15 | Delete record | `DELETE /api/records/{collection}/{id}` | Admin | Path IDs | `{deleted, id}` |
| 16 | Change stage | `POST /api/records/{collection}/{id}/transition` | Bearer | `{stage}` | `{record{}}` |
| 17 | Add comment | `POST /api/records/{collection}/{id}/comments` | Bearer | `{text}` | `{comment{id,author,text,at}}` |
| 18 | Related records | `GET /api/records/{collection}/{id}/related` | Bearer | Path IDs | `{related[{collection,record{}}]}` |
| 19 | Activity & audit | `GET /api/records/{collection}/{id}/activity` | Bearer | Path IDs | `{history[],audit[]}` |
| 20 | Home dashboard | `GET /api/home` | Bearer | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | `{user,greeting,counts{},funnel[],ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¦}` |
| 21 | Leadership insights | `GET /api/insights` | Bearer | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | `{counts{},funnel[],bu_counts[],ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¦}` |
| 22 | My workspace | `GET /api/workspace` | Bearer | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | `{user,counts{},my_ideas[],my_pocs[],ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¦}` |
| 23 | Notifications | `GET /api/notifications` | Bearer | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | `{items[],unread}` |
| 24 | Mark one read | `POST /api/notifications/{id}/read` | Bearer | Path: notification ID | `{notification{}}` |
| 25 | Mark all read | `POST /api/notifications/read-all` | Bearer | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | `{updated}` |
| 26 | Search | `GET /api/search` | Bearer | Query: `q` | `{query,groups[{key,label,items[]}],answer}` |
| 27 | Ask (grounded) | `POST /api/ask` | Bearer | `{question}` | `{question,answer,groups[],grounding[]}` |
| 28 | AI Idea Coach | `POST /api/ai/coach` | Bearer | `{input}` (ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â°Ãƒâ€šÃ‚Â¥30 chars) | `{input,suggestions[{key,label,text}],model,generated_at,notice}` |
| 29 | Similar ideas | `GET /api/ideas/{id}/similar` | Bearer | Path: idea ID; `?limit=1..10` | `{source{},matches[{record{},score,common[]}],notice}` |
| 30 | Record similarity decision | `POST /api/ideas/{id}/similarity-decision` | Bearer | `{target_id,decision,score?,reason?}` | `{review{}}` |
| 31 | Reset demo | `POST /api/admin/reset` | Admin | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | `{reset:true}` |

---

## 4. Auth endpoints

### 4.1 Login ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â `POST /api/auth/login`

| Item | Structure |
| --- | --- |
| Request body | `{ "email": string, "password": string \| null }` |
| Success | `200 { "token": string, "token_type": "bearer", "user": User }` |
| Errors | `400` empty password ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· `401` unknown email |

```json
{
  "token": "VVNTLTAxfDE3OTk5OTk5OTk.3f9c1aÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¦signature",
  "token_type": "bearer",
  "user": {
    "id": "USR-01",
    "User ID": "USR-01",
    "Name": "Priya Raman",
    "Email": "priya.raman@northstar.example",
    "Designation": "Innovation Program Lead",
    "Business Unit": "Technology & Platforms",
    "Location": "Bengaluru",
    "Application Roles": ["Administrator", "Idea Owner", "Sponsor / Leader"],
    "Notification Preference": ["In-app", "Email", "Daily digest"],
    "Active Status": true
  }
}
```

### 4.2 Other auth calls

| Endpoint | Input | Response |
| --- | --- | --- |
| `GET /api/auth/demo-users` | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | `{ users: [{ id, name, email, designation, business_unit, roles[] }], note }` |
| `GET /api/auth/me` | Bearer token | `{ user: User }` |
| `PATCH /api/auth/me` | Any of: `Name`, `Designation`, `Business Unit`, `Account / Project`, `Department / Practice`, `Location`, `Manager`, `Skills / Expertise`, `Areas of Interest`, `Notification Preference`, `Application Roles`, `Email` | `{ user: User }` |

**User object:** `id`, `User ID`, `Employee ID`, `Name`, `Email`, `Business Unit`,
`Account / Project`, `Department / Practice`, `Location`, `Designation`,
`Manager`, `Skills / Expertise[]`, `Areas of Interest[]`, `Profile Photo / Avatar`,
`Application Roles[]`, `Notification Preference[]`, `Active Status`, `createdAt`,
`updatedAt`.

---

## 5. Metadata endpoints

These endpoints are the **authoritative input schema** for every collection. The
mobile app renders forms directly from them.

### 5.1 `GET /api/meta/screens`

```json
{
  "screens": [
    {
      "slug": "problems",
      "label": "Problem Bank",
      "collection": "problems",
      "area": "Discover",
      "icon": "compass",
      "record_count": 8
    }
  ]
}
```

### 5.2 `GET /api/meta/collections`

```json
{
  "collections": [
    {
      "key": "ideas",
      "label": "Idea",
      "area": "Think",
      "icon": "bulb",
      "field_count": 29,
      "columns": ["Idea ID", "Idea Title", "Idea Owner", "Solution Type", "Expected Hours Saved", "Board Stage"],
      "status_field": "Board Stage",
      "read_only": false
    }
  ]
}
```

### 5.3 `GET /api/meta/collections/{collection}`

| Top-level key | Structure |
| --- | --- |
| `collection.key` | `string` ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â API collection key |
| `collection.label` | `string` |
| `collection.module_num` | `int` ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â specification module number (1ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œ30) |
| `collection.id_prefix` | `string` ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â e.g. `IDEA` |
| `collection.id_field` | `string` ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â e.g. `Idea ID` |
| `collection.title_field` | `string` ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â display title field |
| `collection.owner_field` | `string \| null` |
| `collection.subtitle_field` | `string \| null` |
| `collection.status_field` | `string \| null` ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â workflow field |
| `collection.statuses` | `string[]` ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â allowed stages |
| `collection.required` | `string[]` ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â mandatory field names |
| `collection.search` | `string[]` ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â searchable fields |
| `collection.filters` | `string[]` ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â recommended filter fields |
| `collection.columns` | `string[]` ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â list-column field names |
| `collection.computed` | `string[]` ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â server-calculated fields |
| `collection.read_only` | `bool` |
| `collection.fields` | `Field[]` |
| `collection.lookup_options` | `{ [fieldName]: LookupOption[] }` |

**Field object**

| Key | Type | Description |
| --- | --- | --- |
| `name` | string | Exact field name used in create/update payloads |
| `type` | string | Specification type, e.g. `Text`, `Long text`, `Dropdown`, `Lookup`, `Rating 1-5`, `Currency` |
| `desc` | string | Purpose / description |
| `control` | string | UI control: `text`, `textarea`, `select`, `status`, `lookup`, `person`, `chips`, `files`, `date`, `number`, `currency`, `percent`, `score`, `rating`, `boolean`, `readonly` |
| `options` | string[] | Allowed values for select/status fields |
| `lookup` | string \| null | Target collection for lookup fields |

**LookupOption:** `{ "id": "IDEA-2001", "label": "IDEA-2001 ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· KYC CopilotÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¦", "value": "IDEA-2001 ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· KYC CopilotÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¦" }`

```json
{
  "collection": {
    "key": "ideas",
    "label": "Idea",
    "status_field": "Board Stage",
    "statuses": ["Submitted", "Screening", "Under Challenge", "Clarification", "Selected", "POC", "Conquered", "Parked", "Rejected"],
    "required": ["Idea Title", "Linked Problem", "Idea Owner", "Solution Summary"],
    "fields": [
      {
        "name": "Expected Hours Saved",
        "type": "Number + Unit",
        "desc": "Projected monthly or annual hours saved.",
        "control": "number",
        "options": [],
        "lookup": null
      },
      {
        "name": "Linked Problem",
        "type": "Lookup",
        "desc": "Problem Bank record addressed by the idea.",
        "control": "lookup",
        "options": [],
        "lookup": "problems"
      }
    ],
    "lookup_options": {
      "Linked Problem": [
        { "id": "PRB-1001", "label": "PRB-1001 ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· Manual KYC document review delays onboarding by 3.5 days", "value": "PRB-1001 ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· Manual KYC document review delays onboarding by 3.5 days" }
      ]
    }
  }
}
```

---

## 6. Generic record endpoints

### 6.1 Record object

Every record is a flat JSON object. Field names are **exact specification names**
(including spaces and slashes). The server adds:

| Key | Type | Description |
| --- | --- | --- |
| `id` | string | Server-generated record key, e.g. `PRB-1009`, `IDEA-2010` |
| `_display_title` | string | Human-friendly title computed by the server |
| `comments` | array | `[{ id, author, text, at }]` |
| `history` | array | `[{ at, user, action, detail }]` |
| `createdAt` | ISO-8601 string | Creation timestamp |
| `updatedAt` | ISO-8601 string | Last update timestamp |
| *spec fields* | string / number / bool / array | Depends on the collection schema |
| *computed fields* | number / string | Evaluations, readiness, risks, metrics, benefits, POC health |

Unset fields may be omitted or store an empty string/array, depending on the client.
Dates use ISO-8601 (`YYYY-MM-DD` or full timestamp).

**Computed fields by collection**

| Collection | Computed fields |
| --- | --- |
| `evaluations` | `Overall Score` (0ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œ5) |
| `readiness` | `Overall Readiness` (0ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œ5) |
| `risks` | `Severity` (probability ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â impact, 1ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œ25) |
| `metrics` | `Improvement` (absolute + percentage) |
| `benefits` | `Current Total Hours`, `Monthly / Annual Hours Saved`, `Current / Future Annual Cost`, `Cost Avoidance`, `Net Annual Benefit`, `Payback Period` |
| `pocs` | `Status / Progress / Health` (combined display) |

### 6.2 List records ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â `GET /api/records/{collection}`

**Query parameters**

| Param | Type | Default | Description |
| --- | --- | --- | --- |
| `q` | string | `""` | Case-insensitive search across the collection's search fields |
| `limit` | int | `50` | Page size, 1ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œ200 |
| `offset` | int | `0` | Pagination offset |
| `sort` | enum | `updated` | `updated`, `created`, `title`, `status` |
| `<field>` | string | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | Exact-match filter; repeat for multiple fields (array fields match membership) |

Example: `GET /api/records/problems?q=kyc&limit=10&Problem%20Category=Operations&Status=Ideas%20Proposed`

**Response**

```json
{
  "items": [
    {
      "id": "PRB-1001",
      "Problem ID": "PRB-1001",
      "Problem Title": "Manual KYC document review delays onboarding by 3.5 days",
      "Problem Category": "Operations",
      "Business Unit": "Banking & Financial Services",
      "Problem Owner": "Arjun Mehta",
      "Priority": "High",
      "Status": "Ideas Proposed",
      "Current Cost": 46500,
      "_display_title": "Manual KYC document review delays onboarding by 3.5 days",
      "comments": [],
      "createdAt": "2026-06-18T00:00:00+00:00",
      "updatedAt": "2026-12-08T00:00:00+00:00"
    }
  ],
  "total": 8,
  "limit": 10,
  "offset": 0,
  "collection": "problems"
}
```

### 6.3 Create record ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â `POST /api/records/{collection}`

| Item | Structure |
| --- | --- |
| Body | Flat map of field names ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ values |
| Auto-ID | The server generates `id` and the collection's ID field, e.g. `PRB-1009` |
| Defaults | Status defaults to the first workflow stage if omitted |
| Validation | Required fields (table in ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â§9) ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ `400` when missing |
| Response | `200 { "record": Record }` |
| Side effects | Writes a `history` entry and an audit event |

```json
{
  "Problem Title": "Manual contract review delays deal closure",
  "Problem Statement": "Legal review averages 4.2 days across 260 contracts per quarter.",
  "Problem Category": "Operations",
  "Business Unit": "Banking & Financial Services",
  "Problem Owner": "Priya Raman",
  "Current Effort": "120 h/month",
  "Current Cost": 9000,
  "Priority": "Medium",
  "Status": "Draft"
}
```

### 6.4 Get / update / delete

| Name | Method & URL | Input | Response |
| --- | --- | --- | --- |
| Get record | `GET /api/records/{collection}/{id}` | Path IDs | `{ record, related: [{ collection, record }], collection_meta }` |
| Update record | `PATCH /api/records/{collection}/{id}` | Partial field map | `{ record }` ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â system fields (`id`, timestamps, history) are protected |
| Delete record | `DELETE /api/records/{collection}/{id}` | Path IDs; Administrator role | `{ deleted: true, id }` |

### 6.5 Workflow, comments, relations, activity

| Name | Method & URL | Input | Response |
| --- | --- | --- | --- |
| Change stage | `POST /api/records/{collection}/{id}/transition` | `{ "stage": "Selected" }`; must be in `statuses` | `{ record }` |
| Add comment | `POST /api/records/{collection}/{id}/comments` | `{ "text": "Compliance review completed." }` | `{ comment: { id, author, text, at } }` |
| Related records | `GET /api/records/{collection}/{id}/related` | Path IDs | `{ related: [{ collection, record }] }` |
| Activity | `GET /api/records/{collection}/{id}/activity` | Path IDs | `{ history: [], audit: [] }` |

```json
// transition response (abridged)
{
  "record": {
    "id": "IDEA-2001",
    "Idea Title": "KYC Copilot with agentic document checks",
    "Board Stage": "Selected",
    "updatedAt": "2026-12-10T12:55:03+00:00",
    "history": [
      { "at": "2026-12-10T12:55:03+00:00", "user": "Priya Raman", "action": "Stage changed", "detail": "POC ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ Selected" }
    ]
  }
}
```

**Activity record:** `{ at, user, action, detail }`
**Audit record:** `id`, `Audit ID`, `Object Type / Object ID`, `Action`, `User`,
`Old Value / New Value`, `Timestamp / Source`, `Workflow Transition`,
`Approval / Decision Reference`.

---

## 7. Dashboard endpoints

### 7.1 `GET /api/home`

| Key | Structure |
| --- | --- |
| `user` | User object |
| `greeting` | string |
| `counts` | `{problems, ideas, pocs, running, conquered, evaluations, stories, reused, accelerators, unread}` |
| `funnel` | `[{name, value, color}]` |
| `conversions` | `[{from, to, pct}]` |
| `pipeline` | number ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â estimated net annual benefit |
| `net_validated` | number |
| `hours_validated` | number |
| `validated_count` | number |
| `realization_rate` | number (percent) |
| `benefit_maturity` | `{Estimated, Measured, Validated, Realized}` counts |
| `attention` | `[{tone, icon, title, sub, meta, collection, id}]` |
| `recent_activity` | audit records[] |
| `top_ideas` | idea records[] |
| `lifecycle` | `{discover, think, challenge, conquer, amplify}` |

### 7.2 `GET /api/insights`

Adds to the analytics payload:

| Key | Structure |
| --- | --- |
| `bu_counts` | `[{name, ideas, problems}]` |
| `time_measures` | `{avg_poc_weeks, completed, open_risks}` |
| `estimated_count` | number |
| `attention`, `recent_activity` | as above |

### 7.3 `GET /api/workspace`

| Key | Structure |
| --- | --- |
| `user` | User object |
| `counts` | `{ideas, pocs, reviews, notifications, contributions}` |
| `my_ideas` | idea records[] |
| `my_pocs` | POC records[] |
| `my_reviews` | evaluation records[] |
| `notifications` | notification records[] |
| `actions` | action-required notification records[] |

### 7.4 Notifications

| Name | Method & URL | Input | Response |
| --- | --- | --- | --- |
| List | `GET /api/notifications` | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | `{ items: Notification[], unread: int }` |
| Mark one | `POST /api/notifications/{notificationId}/read` | Path ID | `{ notification }` |
| Mark all | `POST /api/notifications/read-all` | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | `{ updated: int }` |

**Notification keys:** `id`, `Notification ID / Recipient`, `Type / Priority`,
`Title / Message`, `Related Object / Action Link`, `Channel[]`,
`Created / Read / Expiry`, `Action Required`, `Delivery Preference`.

---

## 8. Search & AI endpoints

### 8.1 `GET /api/search?q={query}`

| Key | Structure |
| --- | --- |
| `query` | string |
| `groups` | `[{key, label, items: [{record, score, hit_field}]}]` |
| `answer` | string ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â grounded portfolio synthesis |

### 8.2 `POST /api/ask`

| Item | Structure |
| --- | --- |
| Request | `{ "question": "Which KYC benefits are validated?" }` |
| Response | `{question, answer, groups[], grounding: [{collection, label, id, title}]}` |

### 8.3 `POST /api/ai/coach`

| Item | Structure |
| --- | --- |
| Request | `{ "input": "Describe the problem, process, pain points and objectiveÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¦" }` ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â minimum 30 characters |
| Response | `{ input, suggestions: [{key, label, text}], model, generated_at, notice }` |
| Suggestion keys | `problem`, `title`, `approach`, `ai`, `tech`, `kpi`, `poc`, `risk`, `reuse` (9 items) |
| Note | Deterministic simulated AI. Suggestions require explicit human acceptance before saving. |

```json
{
  "input": "Our team manually reviews KYC documents. It takes 18 minutes per file and 38% need rework.",
  "suggestions": [
    { "key": "title", "label": "Recommended title", "text": "Agentic document verification copilot with an evidence trail" },
    { "key": "poc", "label": "POC hypothesis / scope", "text": "If the copilot prepares decisions for one document familyÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¦" }
  ],
  "model": "coach-v1.2 (deterministic demo)",
  "generated_at": "2026-12-10T12:40:00+00:00",
  "notice": "AI suggestions are advisory. Review, edit or reject each suggestion before saving or publishing."
}
```

### 8.4 Similar ideas

| Name | Method & URL | Input | Response |
| --- | --- | --- | --- |
| Get matches | `GET /api/ideas/{ideaId}/similar?limit=5` | Path idea ID; `limit` 1ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œ10 | `{source, matches: [{record, score, common[]}], notice}` |
| Record decision | `POST /api/ideas/{ideaId}/similarity-decision` | `{target_id, decision, score?, reason?}` | `{review}` |

Valid decisions: `Continue`, `Link`, `Collaborate`, `Merge`, `Join existing`, `Not related`.

---

## 9. Collections and required input fields

Collection keys are **case-sensitive** and used in `/api/records/{collection}`.
Required fields for `POST`; send other schema fields as needed.

| # | Module | Collection key | ID prefix | Status field | Required fields |
| --- | --- | --- | --- | --- | --- |
| 1 | Login & User Profile | `users` | USR | Active Status | Name, Email |
| 2 | Problem Bank | `problems` | PRB | Status | Problem Title, Problem Statement, Business Unit, Problem Owner |
| 3 | Submit Problem (wizard) | `problems` | PRB | Status | Same as Problem Bank |
| 4 | Explore Ideas | `ideas` | IDEA | Board Stage | Idea Title, Linked Problem, Idea Owner, Solution Summary |
| 5 | Idea Submission | `ideas` | IDEA | Board Stage | Same as Explore Ideas |
| 6 | AI Idea Coach | `coachSessions` | COA | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â |
| 7 | Similarity Review | `similarityReviews` | SIM | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â |
| 8 | Innovation Canvas | `canvases` | CNV | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | Canvas Title, Problem, Proposed Solution |
| 9 | Challenge Board | `ideas` | IDEA | Board Stage | Same as Idea Submission |
| 10 | SME Evaluation | `evaluations` | EVA | Status | Linked Idea, Reviewer / SME Category, Decision |
| 11 | Innovation Readiness | `readiness` | RDY | Status | Linked Idea, Human Decision |
| 12 | POC Workspace | `pocs` | POC | Status | POC ID / Title, Owner / Technical Lead / Sponsor, Objective / Hypothesis |
| 13 | POC Experiments | `experiments` | EXP | Status | Experiment ID / Title, Hypothesis, Conclusion |
| 14 | Architecture & Design | `architectures` | ARC | Status | Architecture Name / Diagram, Linked POC |
| 15 | Risk Register | `risks` | RSK | Status | Risk Description, Risk Owner |
| 15 | Dependency Register | `dependencies` | DEP | Status | Dependency Description, Dependency Team / Owner |
| 15 | Decision Register | `decisions` | DEC | Status | Decision, Decision Maker |
| 16 | Impact Measurement | `metrics` | MET | Status | Metric ID / Name, Unit / Definition |
| 17 | Benefit Calculator | `benefits` | BEN | Benefit Maturity | Benefit Name, Benefit Owner / Validator |
| 18 | Success Stories | `stories` | STY | Publication Status | Story ID / Title, The Challenge, Validated Impact |
| 19 | Accelerator Marketplace | `accelerators` | ACC | Maturity | Accelerator ID / Name / Version, Owner / Team / Category |
| 20 | AI Agent Gallery | `agents` | AGT | Review Status | Agent ID / Name / Type, Owner / Domain / Target Users, Description / Problem Solved |
| 21 | Leadership Dashboard | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | Read-only aggregation endpoint |
| 22 | My Workspace | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | Read-only aggregation endpoint |
| 23 | Collaboration | `discussions` | DSC | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | Comment, Author |
| 23 | Collaboration requests | `collabRequests` | COL | Status | Purpose / Expected Contribution, Collaboration Recipient |
| 24 | Notifications | `notifications` | NTF | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | Title / Message |
| 25 | Workflow Administration | `workflows` | WF | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | Workflow / Object Type, Stage / Sequence |
| 26 | Master Data | `masterdata` | MD | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | Master Type, Master ID / Name |
| 27 | Role & Access | `access` | ACL | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | User / Role, Permissions |
| 28 | AI Governance | `aigovernance` | AIG | Review Status | AI Use Case ID / Purpose, AI Risk Level, Production Owner / Monitoring |
| 29 | Audit & Activity | `audit` | AUD | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | Read-only |
| 30 | Global Search & Ask | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â | Search/Ask endpoints |

---

## 10. Status vocabularies

| Collection | Allowed stages (`transition` / status field) |
| --- | --- |
| `problems` | Draft, Published, Exploring, Ideas Proposed, Selected, Closed |
| `ideas` (Board Stage) | Submitted, Screening, Under Challenge, Clarification, Selected, POC, Conquered, Parked, Rejected |
| `evaluations`, `readiness` | Draft, In Review, Completed |
| `pocs` | Planned, In Progress, On Hold, Completed, Conquered, Stopped |
| `experiments` | Planned, Running, Completed, Stopped |
| `architectures` | Draft, In Review, Approved |
| `risks` | Open, Mitigating, Closed |
| `dependencies` | Open, At Risk, Resolved |
| `decisions` | Proposed, Approved, Rejected, Superseded |
| `metrics` | Baseline Set, Measuring, Validated, Realized |
| `benefits` (Benefit Maturity) | Estimated, Measured, Validated, Realized |
| `stories` (Publication Status) | Draft, Review, Approved, Published, Archived |
| `accelerators` (Maturity) | Concept, POC, Pilot, Production Ready, Reusable, Enterprise Standard |
| `agents` (Review Status) | Draft, In Review, Approved, Restricted, Retired |
| `collabRequests` | Invited, Accepted, Declined, Completed |
| `aigovernance` (Review Status) | Not Started, In Review, Approved, Conditional, Rejected |

Stage transitions are validated against `collection.statuses`. Every transition
writes an audit event and a record history entry.

---

## 11. Error format

All errors are JSON:

```json
{ "detail": "Missing required fields: Idea Owner" }
```

| Status | Meaning | Typical cause |
| --- | --- | --- |
| `400` | Bad request | Missing required fields, invalid stage, empty comment, coach input <30 chars |
| `401` | Unauthorized | Missing/invalid/expired bearer token, unknown demo email |
| `403` | Forbidden | Delete or reset without Administrator role; read-only collection |
| `404` | Not found | Unknown collection, record or notification |
| `422` | Validation error | FastAPI parameter/body validation (e.g. limit out of range) |
| `500` | Server error | Unhandled backend error |

---

## 12. Quick start (cURL)

```bash
BASE=https://penalties-timing-down-bruce.trycloudflare.com

# 1. Login
TOKEN=$(curl -s -X POST "$BASE/api/auth/login" \
  -H "Content-Type: application/json" \
  -d '{"email":"priya.raman@northstar.example","password":"demo1234"}' \
  | python -c "import sys,json; print(json.load(sys.stdin)['token'])")

# 2. List problems
curl -s "$BASE/api/records/problems?limit=5&q=kyc" \
  -H "Authorization: Bearer $TOKEN"

# 3. Read a record
curl -s "$BASE/api/records/ideas/IDEA-2001" \
  -H "Authorization: Bearer $TOKEN"

# 4. Create a problem
curl -s -X POST "$BASE/api/records/problems" \
  -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
  -d '{
    "Problem Title":"Manual contract review delays deal closure",
    "Problem Statement":"Legal review averages 4.2 days across 260 contracts per quarter.",
    "Problem Category":"Operations",
    "Business Unit":"Banking & Financial Services",
    "Problem Owner":"Priya Raman",
    "Status":"Draft"
  }'

# 5. Move an idea through the workflow
curl -s -X POST "$BASE/api/records/ideas/IDEA-2001/transition" \
  -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
  -d '{"stage":"Selected"}'

# 6. Ask a grounded question
curl -s -X POST "$BASE/api/ask" \
  -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
  -d '{"question":"Which KYC benefits are validated?"}'
```

---

## 13. Notes for mobile integration

1. **Discovery first:** read `tunnel.json`; fall back to the saved base URL.
2. **Login once:** persist `token`; send `Authorization: Bearer <token>` on every protected call.
3. **Metadata-driven forms:** load `/api/meta/collections/{key}` and render `control` types; `required` lists mandatory fields.
4. **Lookups:** use `lookup_options[fieldName]`; store the option's `value` exactly as provided.
5. **Record identity:** use the server `id` for URLs; the display ID field (e.g. `Problem ID`) is separate.
6. **Computed values:** values such as `Net Annual Benefit`, `Overall Score`, `Severity` and `Improvement` are returned by the server ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â do not recalculate client-side.
7. **Estimated vs validated:** keep `Benefit Maturity` visible; never blend estimated and validated value.
8. **Pagination:** use `limit`/`offset`; `total` is the unpaged count.
9. **Offline handling:** the API returns a single `detail` string for errors; show it and offer retry.
10. **Security:** demo bearer tokens; replace with SSO/Entra ID before production and disable wildcard CORS.

