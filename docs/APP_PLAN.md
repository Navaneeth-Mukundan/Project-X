# Project X: App plan v1

Flutter app · Node.js + MongoDB backend · Dark, professional, picture-first.
Companion files: `API_CONTRACT.md` (backend rulebook), `docs/mock/INFY.json` (sample data).

---

## 0. The rules we never break

1. **Picture first, one line second, details on tap.** No paragraphs on main screens.
2. **Every number shows its source and "last updated".** No bare numbers anywhere.
3. **Explain, never advise.** No "buy", "sell", "target", "should" in any copy.
4. **Never crash, never blank.** If fresh data fails, show the last good data with its time.
5. **Log in once, stay logged in.** Only "Log out" logs you out.
6. **No ads, no spam pushes, minimal permissions.** No SMS, contacts or location access.

---

## 1. Bottom navigation (4 tabs)

| # | Tab | Icon | Why it's here |
|---|---|---|---|
| 1 | **Home** | house | Market at a glance + search bar + what moved in *your* stocks |
| 2 | **Watchlist** | star | The daily habit. Users open the app to check their stocks |
| 3 | **Alerts** | bell | Price + red-flag alerts. The reason they come back without opening the app |
| 4 | **Profile** | person | Account, settings, help, legal, log out |

Search is not a tab: it lives as a big search bar at the top of Home, and opens full screen.
Company screen is not a tab: it opens on top of any tab (from search, watchlist, alerts, pushes).

---

## 2. Tech stack (Flutter)

| Need | Package |
|---|---|
| State management | `provider` |
| Routing + deep links | `go_router` (StatefulShellRoute for the 4 tabs) |
| Networking | `dio` + interceptor for auth token + retry |
| Models | `freezed` + `json_serializable` |
| Local cache | `hive_ce` (last good data per screen) |
| Secure storage | `flutter_secure_storage` |
| Auth | `firebase_auth` (email + password) + `google_sign_in` + `sign_in_with_apple` |
| Push | `firebase_messaging` + `flutter_local_notifications` |
| Crash + analytics | `firebase_crashlytics` + `firebase_analytics` |
| Remote flags / force update | `firebase_remote_config` |
| Charts | `fl_chart` (line chart v1) |
| Fonts | bundled Inter + Space Grotesk (no runtime download) |
| Skeleton loading | `skeletonizer` |

**Auth choice:** Firebase Auth handles login on the device and refreshes tokens forever on its own.
Our backend verifies the Firebase ID token with `firebase-admin`. That's the cheapest way to get "never logged out".
(This replaces `/auth/google` + `/auth/refresh` in the contract: see section 9.)

---

## 3. Folder structure (feature-first)

```
lib/
  main.dart
  app.dart                      # MaterialApp.router, theme, providers
  core/
    theme/                      # colors.dart, typography.dart, spacing.dart, theme.dart
    router/                     # app_router.dart, routes.dart, deep_links.dart
    network/                    # api_client.dart, auth_interceptor.dart, api_error.dart
    cache/                      # cache_store.dart (hive), cache_policy.dart
    storage/                    # secure_store.dart, prefs.dart
    analytics/                  # analytics.dart (event names in one place)
    config/                     # env.dart, remote_config.dart
    utils/                      # formatters.dart (₹, Cr, %, time ago), debounce.dart
    widgets/                    # shared UI kit (section 6)
  shared/
    models/                     # Metric, Status, ... (section 5)
  features/
    startup/                    # M1
    onboarding/                 # M2
    auth/                       # M3
    home/                       # M4
    search/                     # M5
    company/                    # M6 (+ chart, health detail)
    watchlist/                  # M7
    alerts/                     # M8
    notifications/              # M9
    profile/                    # M10
    learn/                      # M11 (glossary)
```

Each feature folder has the same inside:
```
feature/
  data/          # repository + api calls + cache
  domain/        # models only this feature uses
  presentation/  # screens, widgets, ChangeNotifier controllers
```

---

## 4. Modules (in the order a user meets them)

Every screen handles **5 states**: loading (skeleton), data, empty, error (retry), stale (cached + amber "Last updated 2h ago" bar).

### M0 · Core (build first, everything uses it)
- Theme (section 7), formatters, API client with auth + retry, cache store, error mapping
- Connectivity banner: "You're offline. Showing saved data."
- Crashlytics + analytics wired from day 1

### M1 · Startup
- **Splash**: logo on `bg` color, max 1.5 s
- Checks, in order: force update (remote config min version) → maintenance flag → first launch? → logged in?
- Routes to: Update screen · Maintenance screen · Onboarding · Login · Home
- **Update screen**: "A new version is ready" + Update button (store link). Firebase Remote Config: `min_app_version` (installed version below it forces this screen), `store_url`
- **Maintenance screen**: "Back in a few minutes" + last updated time. Remote Config: `maintenance_mode` (bool), `maintenance_message`. Defaults are in `remoteconfig.template.json` (deploy with `firebase deploy --only remoteconfig`). A failed or slow fetch (over 1.5 s) never blocks the app

### M2 · Onboarding (first launch only)
- 3 swipe cards, each one picture + one line:
  1. "Any Indian stock, understood in 30 seconds"
  2. "Real numbers. Source and time on every one."
  3. "Red flags you'd never find yourself"
- **Disclaimer card** (must tap "I understand"): "Project X explains companies. It doesn't tell you what to buy or sell. Not investment advice."
- Skip button on cards 1–3, not on the disclaimer

### M3 · Auth (sign up and log in are the same flow)
- **Login screen**: logo, one line, Continue with Google · Continue with Apple (iOS) · divider "or" · email + password fields · Log in button · "Forgot password?" · "New here? Create account"
- **Sign up screen**: name · email · password (min 8 chars, show/hide eye, strength hint) · confirm password · accept Terms + Privacy checkbox · Create account
- **Verify email**: after sign up, Firebase sends a link. Screen says "Check your inbox" + Resend (60 s cooldown) + "I've verified" button. Users can browse while unverified; alerts and push need a verified email
- **Forgot password**: email field → Firebase reset email → "Check your inbox" → back to login
- **Change password** lives in Profile → Account (email users only; asks current password first)
- **First-time setup** (only for new users): name (pre-filled from Google/Apple/sign up) → optional "How do you invest?" chips: Just starting · Few years · Trade daily (used for future personalisation, skippable)
- Google/Apple users accept Terms + Privacy on first setup
- After login: register FCM token → Home
- Errors: no internet, cancelled, wrong password, no account with this email, email already in use (suggest log in), weak password, too many attempts (wait), account disabled. Always human words, never Firebase error codes.

### M4 · Home (tab 1)
Top to bottom:
1. Greeting + date ("Good morning, bro" style: first name) + small bell dot if unread alerts
2. **Search bar** (tap → M5)
3. **Market strip**: Nifty 50 · Sensex · Bank Nifty, price + % change, swipeable chips, delayed tag
4. **Your stocks today**: watchlist sorted by biggest move, mini rows with "why it moved" one-liner (max 5, "See all" → Watchlist tab)
5. **Red flags in your watchlist**: only shows if any `watch`/`bad` exists
6. **Recently viewed**: horizontal cards
7. **Most searched today** (top 10, from our own search data)
- Empty watchlist: "Star a stock to see it here" + Search button
- Pull to refresh

### M5 · Search (full screen, from Home)
- Autofocus field, 250 ms debounce, min 2 characters
- Before typing: recent searches (local, clear all) + most searched
- Results row: symbol, name, exchange, sector, star toggle
- Tap → Company. Back keeps the query
- No results: "No company found for 'xyz'. Try the NSE symbol."

### M6 · Company (opens on top of any tab)
Same layout as the mockup:
1. Top bar: back · `NSE · INFY` · bell (create alert) · star (watchlist) · share
2. Name, sector, cap size
3. Price (big) + change + "Delayed 15 min · NSE · Updated 3:45 PM"
4. **Chart**: line, range pills 1D 1W 1M 1Y 5Y, drag to scrub (price + date tooltip), colored by period change
5. **Why it moved today** card (hidden on quiet days)
6. **Health at a glance**: 4 cards in a 2×2 grid (Profit, Debt, Valuation, Dividends)
7. **Red flags** card
8. **What they do** + revenue split bar
9. Trust note (source + basis)
- **Health detail sheet** (tap any health card): bigger visual, 5-year history, "What this means" (2–3 lines), "How we calculate it" (basis, source, TTM vs FY), link to glossary term
- **Red flag detail sheet**: what the flag is, why it matters, when it changed, source filing link
- **Share**: image card of the company summary + app link (good free marketing)
- Haptic tick on star / alert create

### M7 · Watchlist (tab 2)
- List rows: symbol, name, price, % change (colored), red-flag badge count
- Sort: My order · Biggest move · A–Z
- Edit mode: drag to reorder, swipe to remove (with Undo snackbar)
- Free limit: unlimited in v1 (one list). Multiple lists = Pro idea later
- Empty state: illustration-free, one line + "Search stocks" button

### M8 · Alerts (tab 3)
- Two segments: **Active** · **History**
- Create alert sheet (from here or Company bell): pick stock → type:
  - Price goes above ₹___
  - Price goes below ₹___
  - Any new red flag
  - Quarterly results are out
- Active row: stock, condition, created date, toggle on/off, swipe delete
- History row: what fired, when, tap → Company
- Limits v1: 20 active alerts per user (protects backend)
- Explain once: "Prices are delayed 15 min, so alerts can be up to 15 min late."

### M9 · Notifications (no screen, a system)
- FCM token saved to backend on login + on token refresh, removed on logout
- Push types: price alert · red flag · results out · (later) weekly summary
- Every push deep-links to the exact screen: `projectx://company/INFY` or `projectx://alerts`
- Max 3 non-alert pushes a week. Never "go Pro" spam
- Android notification channels: Alerts (high) · Updates (normal) so users can mute one

### M10 · Profile (tab 4)
- Header: avatar (initials), name, email, "Member since"
- **Account**: edit name · sign-in method (Google / Apple / Email) · change password (email users)
- **Notifications**: toggles per push type + quiet hours
- **Preferences**: default chart range · number format (₹ Cr / ₹ Lakh Cr)
- **Help**: FAQ · Contact support (in-app form → email, reply within 48 h promise) · Report wrong data (sends symbol + screen + metric)
- **About**: How our data works · Disclaimer · Privacy policy · Terms · App version
- Rate the app · Share the app
- **Log out** (confirm sheet) → clears tokens, cache, FCM token → Login screen
- **Delete account** (required by Play Store + App Store): confirm by typing DELETE (email users re-enter password) → backend deletes user, watchlist, alerts → Login screen

### M11 · Learn / Glossary (small, linked from everywhere)
- 30 terms in v1: PE, TTM, FY, consolidated vs standalone, debt to equity, promoter, pledging, dividend yield, market cap, EPS, ROE, …
- Each term: one-line meaning + one example with real-looking numbers + "Where you see it in the app"
- Opens as a bottom sheet from any ⓘ icon, also searchable from Profile → Help

---

## 5. Shared models (Dart, `shared/models/`)

```dart
enum Status { good, watch, bad, neutral }
enum MetricUnit { inr, inrCr, pct, x, count }

@freezed class Metric        { double? value; MetricUnit unit; String display; String? basis; String source; DateTime asOf; }
@freezed class Quote         { Metric price; Metric change; Metric changePct; int delayMinutes; }
@freezed class WhyMoved      { String say; String source; DateTime asOf; String? link; }

@freezed sealed class HealthCard {          // one per health card, typed visual
  HealthCard.profit({..., List<double> spark});
  HealthCard.debt({..., double gauge});
  HealthCard.valuation({..., double gauge, double peerMark});
  HealthCard.dividends({..., List<bool> streak});
  // common: String key, String title, Status status, String say, Metric metric
}

@freezed class RedFlag       { String key; String title; Status status; String display; }
@freezed class RedFlags      { String summary; List<RedFlag> items; }
@freezed class RevenueSlice  { String label; double pct; }
@freezed class About         { String say; List<RevenueSlice> revenueSplit; }
@freezed class Company       { String symbol, name, exchange, sector, capSize; Quote quote; WhyMoved? whyMoved;
                               List<HealthCard> health; RedFlags redFlags; About about; Meta meta; }
@freezed class Meta          { DateTime generatedAt; String dataDelay; }

@freezed class SearchResult  { String symbol, name, exchange, sector; }
@freezed class ChartPoint    { DateTime t; double c; }
@freezed class ChartData     { String symbol; ChartRange range; String interval; List<ChartPoint> points;
                               double changePct; Status status; String source; DateTime asOf; }
enum ChartRange { d1, w1, m1, y1, y5 }

@freezed class IndexQuote    { String key, name; Metric price; Metric changePct; }   // Nifty, Sensex…
@freezed class WatchItem     { String symbol, name; Metric price; Metric changePct; int flags; String? whyMovedSay; }
enum AlertType { priceAbove, priceBelow, redFlag, results }
@freezed class PriceAlert    { String id, symbol; AlertType type; double? value; bool active; DateTime createdAt; DateTime? firedAt; }
@freezed class UserProfile   { String id, name; String email; String authMethod; bool emailVerified; String experience; DateTime createdAt; NotificationPrefs prefs; }
@freezed class NotificationPrefs { bool priceAlerts, redFlags, results, updates; TimeOfDay? quietFrom, quietTo; }
@freezed class GlossaryTerm  { String key, term, meaning, example; }

sealed class AppError { network, unauthorized, notFound, rateLimited, dataStale, server, unknown }
```

---

## 6. Shared UI kit (`core/widgets/`)

| Widget | What it is |
|---|---|
| `XScaffold` | bg color, safe area, offline banner slot |
| `XCard` | surface, 20 radius, 16–18 padding, optional onTap with press scale 0.98 |
| `XButton` | primary / secondary / ghost / danger, 52 h, 14 radius |
| `XIconButton` | 44×44 round, surface bg |
| `XSearchBar` | 52 h, surface2 bg, search icon |
| `MetricText` | renders a `Metric` big number with tabular figures |
| `SourceLine` | "Source · Updated 3:45 PM" in faint text, tap → "How our data works" |
| `StatusPill` | colored pill from `Status` (text + bg pair) |
| `StatusIcon` | ✓ / ! / ✕ in a 32 circle |
| `PriceChange` | ▲ 1.24% green / ▼ red / neutral grey |
| `SparkBars` | 5 rounded bars from 0–1 list |
| `GaugeBar` | 10 h track + fill or dot + optional peer mark |
| `StreakDots` | 5 dots, filled/empty |
| `SplitBar` | revenue split bar + legend |
| `RangePills` | 1D…5Y selector |
| `XLineChart` | wrapper on fl_chart with scrub tooltip |
| `SectionHeader` | title + optional action ("See all") |
| `XSkeleton` | shimmer shapes matching each card |
| `EmptyState` / `ErrorState` | one line + one button |
| `StaleBanner` | amber bar "Last updated 2h ago" |
| `XBottomSheet` | 28 top radius, drag handle, used for all detail sheets |
| `XSnack` | bottom snackbar with optional Undo |
| `InfoDot` | ⓘ that opens a glossary term |

---

## 7. Design system (locked from the mockup)

Dark theme only in v1 (light theme in v2). Colors are tokens, never hard-coded in widgets.

### Colors
| Token | Hex | Use |
|---|---|---|
| `bg` | `#0B0D10` | app background |
| `surface` | `#14171C` | cards, icon buttons |
| `surface2` | `#1C2027` | chips, search bar, inputs |
| `surface3` | `#232830` | gauge tracks, dividers on cards |
| `border` | `#1E2229` | hairlines, chart grid |
| `navBg` | `#0F1216` | bottom nav |
| `text` | `#F2F4F7` | primary text, numbers |
| `textSecondary` | `#C9CFD6` | body copy |
| `textMuted` | `#9AA3AE` | labels, inactive icons |
| `textFaint` | `#8A939E` | source lines, timestamps |
| `good` / `goodBg` | `#3DD68C` / `#1F2E27` | up, healthy |
| `watch` / `watchBg` | `#F5B544` / `#2B2414` | caution |
| `bad` / `badBg` | `#FF6B6B` / `#2E1A1C` | down, red flag |
| `info` | `#8AB4FF` | links, "why it moved" label, trust icon |
| `accentBlue` | `#6EA8FE` | charts, split bar 1 |
| `accentPurple` | `#A78BFA` | split bar 2 |
| `neutral` | `#5B6470` | split bar rest, peer mark |

Contrast: all text tokens pass 4.5:1 on `surface`. Up/down is never color-only: always ▲/▼ too.

### Typography
| Style | Font | Size / weight | Use |
|---|---|---|---|
| `display` | Space Grotesk | 44 / 600, −2% tracking | price on company screen |
| `h1` | Space Grotesk | 28 / 600 | company name, screen titles |
| `h2` | Space Grotesk | 20 / 600 | section titles |
| `number` | Space Grotesk | 22 / 600 | health card numbers |
| `bodyL` | Inter | 17 / 500 | why it moved line |
| `body` | Inter | 15 / 400 | rows, about text |
| `label` | Inter | 13 / 500 | card labels, `say` lines |
| `caption` | Inter | 12 / 500 | source lines, chips |
| `overline` | Inter | 12 / 600, +8% tracking, caps | "WHY IT MOVED TODAY" |

All numbers use tabular figures so they don't jump when prices change.
Line height 1.4–1.5 for body, 1.1 for display.

### Spacing, shape, motion
- Spacing scale: 4 · 8 · 12 · 16 · 20 · 24 · 32. Screen side padding 16, card padding 16–18, card gap 12
- Radius: cards 20 · sheets 28 (top) · buttons 14 · pills 12 · chips 999
- Touch targets ≥ 44 × 44
- Motion: 200 ms ease-out for presses and tab changes, 300 ms for sheets. Number changes cross-fade, no counting animations. Respect "reduce motion"
- Icons: one stroke set (Lucide), 2 px stroke, 20–22 px
- No gradients except the soft fill under the chart line. No emoji in the UI

---

## 8. Routes

```
/splash
/update                     /maintenance
/onboarding
/login     /signup     /verify-email     /forgot-password     /setup
/home                         (tab 1)
/watchlist                    (tab 2)
/alerts                       (tab 3)
/profile                      (tab 4)
  /profile/account   /profile/change-password   /profile/notifications   /profile/preferences   /profile/help   /profile/about   /profile/delete
/search
/company/:symbol              (+ sheets: health/:key, flag/:key, alert/new)
/learn/:term                  (sheet)
```
Deep links: `projectx://company/INFY`, `projectx://alerts`, and https app links later.

---

## 9. API contract additions (from this plan)

| method | path | for |
|---|---|---|
| POST | `/session` | after Firebase login: create/fetch user (replaces `/auth/google` + `/auth/refresh`) |
| GET / PATCH | `/me` | profile + notification prefs |
| DELETE | `/me` | delete account |
| POST / DELETE | `/devices` | save / remove FCM token |
| GET | `/home` | indices + watchlist movers + red flags + most searched, in one call |
| GET | `/market/indices` | Nifty, Sensex, Bank Nifty |
| PUT | `/watchlist/order` | save reorder |
| PATCH | `/alerts/{id}` | toggle on/off |
| GET | `/alerts/history` | fired alerts |
| GET | `/glossary` | all terms (cached for a week) |
| POST | `/feedback` | contact support + "report wrong data" |

All requests send `Authorization: Bearer <Firebase ID token>`.

---

## 10. Analytics events (only these in v1)

`app_open` · `onboarding_done` · `sign_up(method)` · `login(method)` · `password_reset` · `email_verified` · `search(query_len)` · `company_view(symbol)` · `health_card_open(key)` · `red_flag_open(key)` · `chart_range(range)` · `watchlist_add` · `watchlist_remove` · `alert_create(type)` · `alert_fired_open` · `share_company` · `report_wrong_data` · `logout` · `delete_account`

North-star metric: **% of users who open the app 4+ days a week** (the habit).

---

## 11. Quality bar before launch

- Cold start < 2 s on a ₹10k Android phone. Company screen < 1 s from cache, < 2.5 s fresh
- 60 fps scrolling on the company screen
- Crash-free users ≥ 99.8% (Crashlytics)
- Works offline with cached data on every screen
- App size < 25 MB
- Permissions: internet + notifications only
- Store must-haves: privacy policy URL, data safety form, account deletion, disclaimer in listing
- Test on: small Android (360 wide), big Android, iPhone SE, iPhone Pro Max

---

## 12. Build order (Flutter side)

| Step | Modules | Done when |
|---|---|---|
| 1 | M0 Core + design system + UI kit | A widget gallery screen shows every component |
| 2 | M6 Company on `docs/mock/INFY.json` | Screen matches the mockup, all 5 states work |
| 3 | M5 Search + M4 Home (mock) | Search → company → back flows feel smooth |
| 4 | M7 Watchlist + M8 Alerts (local only) | Star, reorder, create alert, all offline |
| 5 | M1 Startup + M2 Onboarding + M3 Auth | Real Firebase login, never logged out |
| 6 | M10 Profile + M11 Learn + M9 Push | Log out and delete account work end to end |
| 7 | Swap mocks for the real backend | Only the `data/` folders change |

---

## 13. Code rules

These are checked in review. Rule 3 has a test (`test/code_rules_test.dart`).

1. **One API client, on dio.** `lib/core/network/api_client.dart` is the only file that imports dio. It exposes `get/post/put/patch/delete<T>(path, {query, body, parser, cancelToken})` and returns `T` or throws one `AppException` (with an `AppError`).
   - Timeouts: connect 10 s, receive 15 s.
   - Interceptors: attach the Firebase ID token; on 401 refresh the token once and retry, then log out; retry GETs up to 2 times with backoff on timeout and 5xx; log only in debug (never headers).
   - Every status maps to an `AppError`: 2xx ok, 204 no content, 400 badRequest (server message), 401 unauthorized, 403 forbidden, 404 notFound, 408/timeout, 409 conflict, 422 validation (field errors), 429 rateLimited (respect `Retry-After`), 500/502/504 server, 503 maintenance (data stale), no internet offline, cancelled, bad JSON parse. It reads the `{error:{code,message}}` body.
   - Search uses cancel tokens. Repositories call `ApiClient`; screens and controllers never see dio. `MockApiClient` implements the same interface. Tests: `test/core/dio_api_client_test.dart` (http_mock_adapter).
2. **Reuse everything.** If code or UI appears twice, make it a shared widget or helper. Check `lib/core/widgets/` before writing a new widget.
3. **Everything visual is global.** Colors, fonts, text styles, sizes, spacing, radii, icon sizes, durations and shadows live only in `lib/core/theme/`. No hex colors, raw font sizes or raw padding numbers in `lib/features/`. The scan test fails on `Color(0x`, `fontSize:`, `fontFamily:` and number-only `EdgeInsets`.
4. **Realtime with Socket.IO.** One connection (`lib/core/realtime/socket_service.dart`): Firebase token in the handshake, auto reconnect with backoff, join/leave per-symbol rooms (`quote:INFY`), events `quote:update`, `alert:fired`, `flag:new` (see API_CONTRACT.md). Connected while the app is open, disconnected in the background. HTTP stays the source of truth. Controllers listen; screens never touch the socket. `MockSocketService` sends fake ticks every few seconds; tests pass `MockSocketService(tickEvery: null)`.
