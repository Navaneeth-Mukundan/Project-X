# Project X: API contract v1

The rulebook between the Flutter app and the Node backend.
The app only ever talks to our backend, never to TrueData or any vendor.

Base URL: `https://api.projectx.app/v1` (placeholder)
All responses are JSON. All times are ISO 8601 in UTC; the app shows them in IST.

---

## The 3 rules every response follows

**1. Every number is a `Metric`, never a bare number.**
That's how we show source + last-updated everywhere (our trust edge).

```json
{
  "value": 28.4,
  "unit": "x",
  "display": "28.4",
  "basis": "TTM, consolidated",
  "source": "NSE filing",
  "asOf": "2026-12-19T10:15:00Z"
}
```

| field | type | notes |
|---|---|---|
| value | number \| null | raw number; `null` if we don't have it (never fake a 0) |
| unit | string | `INR`, `INR_CR`, `pct`, `x` (ratio), `count` |
| display | string | pre-formatted for the UI: "₹26,000 Cr", "2.6%" |
| basis | string? | "TTM", "FY25", "consolidated", "standalone" |
| source | string | "NSE", "BSE", "NSE filing", "TrueData" |
| asOf | string | when this number was true |

**2. Every judgment is a `Status` the UI turns into a color.**

| status | color | meaning |
|---|---|---|
| `good` | green | healthy |
| `watch` | amber | worth a look |
| `bad` | red | red flag |
| `neutral` | grey | no opinion / not enough data |

**3. Every card has a `say`: one plain-English line, max ~60 characters.**
Explain, never advise. Banned words in `say`: buy, sell, target, should, recommend.

---

## Endpoints

| # | method | path | screen |
|---|---|---|---|
| 1 | GET | `/search?q=infy` | search |
| 2 | GET | `/companies/{symbol}` | company screen (everything except chart) |
| 3 | GET | `/companies/{symbol}/chart?range=1Y` | price chart |
| 4 | GET | `/watchlist` | watchlist |
| 5 | POST | `/watchlist` | add `{ "symbol": "INFY" }` |
| 6 | DELETE | `/watchlist/{symbol}` | remove |
| 7 | GET | `/alerts` | alerts list |
| 8 | POST | `/alerts` | create alert |
| 9 | DELETE | `/alerts/{id}` | delete alert |
| 10 | POST | `/session` | after Firebase login: create or fetch the user |
| 11 | GET · PATCH · DELETE | `/me` | profile + notification prefs · delete account |
| 12 | POST · DELETE | `/devices` | save / remove FCM push token |
| 13 | GET | `/home` | indices + watchlist movers + red flags + most searched |
| 14 | GET | `/market/indices` | Nifty 50, Sensex, Bank Nifty |
| 15 | PUT | `/watchlist/order` | save reorder `{ "symbols": ["INFY", "TCS"] }` |
| 16 | PATCH | `/alerts/{id}` | toggle `{ "active": false }` |
| 17 | GET | `/alerts/history` | fired alerts |
| 18 | GET | `/glossary` | all glossary terms |
| 19 | POST | `/feedback` | support message or "report wrong data" |

Symbols are NSE tickers (`INFY`). BSE-only companies use `BSE:500325` style.

---

### 1. Search: `GET /search?q=infy`

```json
{
  "results": [
    { "symbol": "INFY", "name": "Infosys Ltd", "exchange": "NSE", "sector": "IT services" }
  ]
}
```

### 2. Company: `GET /companies/INFY`

One call fills the whole screen. Full example: `docs/mock/INFY.json`.

```json
{
  "symbol": "INFY",
  "name": "Infosys Ltd",
  "exchange": "NSE",
  "sector": "IT services",
  "capSize": "large",

  "quote": {
    "price":     { Metric },
    "change":    { Metric },
    "changePct": { Metric },
    "delayMinutes": 15
  },

  "whyMoved": {
    "say": "Q3 profit beat expectations…",
    "source": "NSE filing",
    "asOf": "…",
    "link": "https://…"          // optional, the original filing
  },                              // null on a quiet day

  "health": [                     // always these 4, in this order
    { "key": "profit",    "title": "Profit",         "status": "good",  "say": "…", "metric": { Metric }, "spark": [n, n, n, n, n] },
    { "key": "debt",      "title": "Debt",           "status": "good",  "say": "…", "metric": { Metric }, "gauge": 0.06 },
    { "key": "valuation", "title": "Valuation (PE)", "status": "watch", "say": "…", "metric": { Metric }, "gauge": 0.64, "peerMark": 0.38 },
    { "key": "dividends", "title": "Dividends",      "status": "good",  "say": "…", "metric": { Metric }, "streak": [true, true, true, true, true] }
  ],

  "redFlags": {
    "summary": "1 to watch",
    "items": [
      { "key": "pledge",          "title": "Promoter shares pledged", "status": "good",  "display": "0%" },
      { "key": "auditorChange",   "title": "Auditor changed recently", "status": "good",  "display": "No" },
      { "key": "debtRising",      "title": "Debt rising fast",         "status": "good",  "display": "No" },
      { "key": "promoterHolding", "title": "Promoter holding",         "status": "watch", "display": "−0.4% this qtr" }
    ]
  },

  "about": {
    "say": "Builds and runs software and tech systems for big companies…",
    "revenueSplit": [
      { "label": "US", "pct": 60 }, { "label": "Europe", "pct": 26 }, { "label": "Rest", "pct": 14 }
    ]
  },

  "meta": { "generatedAt": "…", "dataDelay": "15 min" }
}
```

Visual helpers (all 0–1, so the app never does finance math):
- `spark`: last 5 values, scaled 0–1 → bar heights
- `gauge`: position on a bar (debt fill, PE dot)
- `peerMark`: where the sector average sits on the same bar
- `streak`: did it pay a dividend each of the last 5 years

### 13. Home: `GET /home`

One call fills the Home tab. Full example: `docs/mock/home.json`.

```json
{
  "user": { "firstName": "Sam", "unreadAlerts": 2 },
  "indices": [
    { "key": "nifty50", "name": "Nifty 50", "price": { Metric }, "changePct": { Metric } }
  ],
  "watchlist": [
    { "symbol": "INFY", "name": "Infosys Ltd", "price": { Metric }, "changePct": { Metric },
      "flags": 1, "whyMovedSay": "Q3 profit beat expectations." }
  ],
  "redFlags": [
    { "symbol": "TSTM", "name": "Test Motors Ltd",
      "flag": { "key": "debtRising", "title": "Debt rising fast", "status": "bad", "display": "Yes" } }
  ],
  "mostSearched": [ { "symbol": "ACME", "name": "Acme Software Ltd", "exchange": "NSE", "sector": "IT services", "changePct": { Metric } } ],
  "meta": { "generatedAt": "…", "dataDelay": "15 min" }
}
```
- `watchlist`: the user's stocks, already sorted by biggest move, at most 5. `whyMovedSay` is `null` on quiet days.
  **Until step 7 the app does not read `watchlist` or `redFlags` from this call** (the mock `home.json` no longer has them). The watchlist is saved on the phone; Home builds both cards from it, using each stock's `/companies/{symbol}` data.
- `redFlags`: only items with status `watch` or `bad`; empty list means the card is hidden.
- `mostSearched`: top 10 from our own search data. Same shape as `/search` results, plus today's `changePct` for the Home chips.
- Recently viewed and recent searches are local to the phone, not part of this response.

### 3. Chart: `GET /companies/INFY/chart?range=1Y`

`range` = `1D` | `1W` | `1M` | `1Y` | `5Y`

```json
{
  "symbol": "INFY",
  "range": "1Y",
  "interval": "1d",
  "points": [ { "t": "2025-12-19T00:00:00Z", "c": 1610.2 }, … ],
  "changePct": 14.3,
  "status": "good",
  "source": "NSE",
  "asOf": "…"
}
```

Line chart only in v1: just close prices (`c`). Candles come in v2 for Pro.

### 4–6. Watchlist

`GET /watchlist`
```json
{
  "items": [
    { "symbol": "INFY", "name": "Infosys Ltd", "price": { Metric }, "changePct": { Metric }, "flags": 1 }
  ]
}
```
`flags` = number of red-flag items with status `watch` or `bad` → small badge on the row.

### 7–9. Alerts

`POST /alerts`
```json
{ "symbol": "INFY", "type": "priceAbove", "value": 1900 }
```
`type` = `priceAbove` | `priceBelow` | `redFlag` | `results`

Response includes `"id"`. The backend checks alerts every time prices refresh and sends a push (FCM).

**Step 4 (local only):** alerts and the watchlist are saved on the phone (Hive) and nothing above is called yet. The app limits itself to 20 not-yet-fired alerts (on or off). A fired alert moves to History with `firedAt` (and an optional `firedNote`). Step 7 replaces the local store with these endpoints.
The notification opens the exact company screen (deep link `projectx://company/INFY`).

### 10. Auth

Sign-in happens in the app with Firebase Auth (Google, Apple, email + password). Firebase refreshes tokens on its own.
Every request sends `Authorization: Bearer <Firebase ID token>`; the backend verifies it with `firebase-admin`.
`POST /session` runs once after login to create or fetch the user:

```json
{ "user": { "id": "u_123", "firstName": "Sam", "email": "sam@example.com", "method": "password", "createdAt": "2026-01-01T00:00:00Z" }, "isNewUser": true }
```

**Users never get logged out unless they tap Log out.**

Screens and details for endpoints 11–19: see `APP_PLAN.md`, sections 4 and 9.

---

## Errors

```json
{ "error": { "code": "NOT_FOUND", "message": "No company with symbol XYZ" } }
```

| HTTP | code | What the app does |
|---|---|---|
| 204 | (no body) | success with nothing to parse |
| 400 | BAD_REQUEST | shows the server `message` |
| 401 | UNAUTHORIZED | gets a fresh Firebase token, retries once, then logs out |
| 403 | FORBIDDEN | "You don't have access to this" |
| 404 | NOT_FOUND | not-found state (never falls back to cache) |
| 408 | TIMEOUT | same as a client timeout |
| 409 | CONFLICT | e.g. alert already exists |
| 422 | VALIDATION | `error.fields` = `{ "email": "Not a valid email" }`, shown under each field |
| 429 | RATE_LIMITED | honours the `Retry-After` header (seconds) |
| 500 / 502 / 504 | SERVER | "Something went wrong on our side" |
| 503 | DATA_STALE / MAINTENANCE | vendor down or maintenance: cached data + "last updated" warning |

Client-side errors (no HTTP status): `offline` (no internet), `timeout` (connect 10 s, receive 15 s), `cancelled` (e.g. an older search), `parse` (bad JSON or an unexpected shape).
GETs are retried up to 2 times with backoff on timeout and 5xx; other verbs never are.

Validation errors add `fields`:

```json
{ "error": { "code": "VALIDATION", "message": "Check the highlighted fields", "fields": { "value": "Must be above 0" } } }
```

Rule: if fresh data fails, **show the last good data with its asOf**. Never show a blank card or a wrong number.

---

## Realtime (Socket.IO)

HTTP stays the source of truth. The socket only pushes updates; a missed push is harmless because the next HTTP fetch has the same data.

- **Server:** `socket.io` on the same Node app (add the Redis adapter when we run more than one instance).
- **Connect:** `wss://<host>/` with the Firebase ID token in the handshake: `auth: { token }`. The server verifies it with `firebase-admin` and rejects with `connect_error` if it is bad. The app sends a fresh token on every reconnect attempt.
- **Reconnect:** automatic, 1 s backoff up to 30 s. The app re-joins its rooms after each reconnect.
- **App lifecycle:** connected while the app is open, disconnected in the background (pushes cover that case).

**Client → server**

| Event | Payload | Meaning |
|---|---|---|
| `join` | `"quote:INFY"` | start receiving prices for INFY |
| `leave` | `"quote:INFY"` | stop |

Rooms: `quote:<SYMBOL>` (public prices) and a private `user:<uid>` the server puts every connection into.

**Server → client**

| Event | Room | Payload |
|---|---|---|
| `quote:update` | `quote:<SYMBOL>` | `{ "symbol": "INFY", "quote": { "price": Metric, "change": Metric, "changePct": Metric, "delayMinutes": 15 } }` (same shape as `company.quote`) |
| `alert:fired` | `user:<uid>` | `{ "id": "a_1", "symbol": "INFY", "firedAt": "...", "firedNote": "Crossed ₹1,900" }` |
| `flag:new` | `user:<uid>` | `{ "symbol": "INFY", "flag": RedFlag }` for a stock in the user's watchlist |

Every number is still a `Metric` with `source` and `asOf`. Prices stay delayed 15 minutes.

---

## Not in v1 (on purpose)
Candles · portfolio / broker sync · screeners · Pro tier

---

## Profile, push and glossary endpoints (step 6, mocked in the app)

| call | body → response |
|---|---|
| `GET /me` | → `{ "id", "prefs": { "priceAlerts", "redFlags", "results", "updates": bool, "quietFrom": "22:00"\|null, "quietTo": "07:00"\|null } }` (quiet hours in IST) |
| `PATCH /me` | `{ "prefs": { …any of the above… } }` → same as GET |
| `DELETE /me` | 204. Deletes the user, watchlist, alerts and devices. The app re-authenticates first, then deletes the Firebase account |
| `POST /devices` | `{ "token": "<FCM token>", "platform": "android" }` → 204. Sent after login (verified email only) and on every token refresh |
| `DELETE /devices` | `{ "token": "…" }` → 204. Sent on log out and before account deletion |
| `GET /glossary` | → `{ "terms": [ { "key", "term", "aliases": [], "meaning", "example", "where" } ] }`. Sample: `docs/mock/glossary.json` |
| `POST /feedback` | support: `{ "type": "support", "message", "email", "appVersion" }`; wrong data: `{ "type": "wrongData", "symbol", "screen", "metric", "message", "appVersion" }` → `{ "id" }`. 422 `fields.message` if a support message is empty |

Push messages carry `data.link` (`projectx://company/INFY` or `projectx://alerts`) and optionally `data.channel` (`alerts` | `updates`). See `PUSH_TESTING.md`.
