# Bershama Phase 2 — Flutter UI Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.
>
> **Status:** DRAFT pending answers to the "Open questions" at the end. Tasks marked **[Q#]** depend on an answer.

**Goal:** Turn every Bershama Phase 1 Figma screen into a working Flutter app (UI only, no backend, mock Dart data, full navigation), plus the 4 Part-1 documentation artifacts and the bonus-eligible structure, for Phase 2 submission.

**Architecture:** Single Flutter app `bershama_mobile`, **feature-first** layout under `lib/`, one screen per Figma frame, one route per screen, shared theme + reusable widgets, a separate **data/repository layer** returning static mock models, and lightweight state management (**Provider** `ChangeNotifier`s) for cart / orders / session / theme. No network, no Firebase, no local database. Screens read only from repositories so APIs can be plugged in later (requirement B.4) without rewriting UI.

**Tech Stack:** Flutter (Dart 3), `provider` (state), Inter font bundled as assets, named routes (`MaterialApp.routes`; `onGenerateRoute` for arguments). No `http` / `dio` / Firebase / sqflite. Light + dark `ThemeData`. `flutter analyze` clean.

**Spec:** Phase 2 brief (`phase 2.pdf`, "Professional Training in Mobile Apps — Project Submission Phase 2"); Phase 1 app/requirements/UI-UX (`Mobile_APP-2.pdf`, "Bershama — Pharmaceutical Logistics & Distribution Mobile App"); visual source of truth = Figma `https://www.figma.com/design/v807f91eFRfLMrX6VWxm4Y/Untitled?node-id=0-1&p=f&t=d3YSsekUatcVgKxY-0` (file key `v807f91eFRfLMrX6VWxm4Y`, page `0:1`, **30 mobile screens + 3 supporting boards**, Android 390×844).

## Global Constraints

Copied verbatim from the spec where applicable; every task inherits these.

- **Deliverable:** Flutter UI Implementation of the Phase 1 UI/UX Design (no APIs / no backend) & Updated Documentation. **[25 pts = 20 base + 5 bonus]**.
- **Continue from Phase 1:** same app idea, system requirements, user flow, UI/UX design. Any change must be justified in section **1.1**.
- **UI only:** turn **every screen** of the design into a working Flutter app with **full navigation between screens**.
- **No APIs or backend:** do not use REST APIs, `http` / `dio`, Firebase, or any remote or local database. **All data shown in the app must be mock (dummy) data written in Dart.**
- **Runs clean:** app must build and run on emulator or physical device **without errors**.
- **Figma note (board 08):** "NO INTERACTIONS ATTACHED... This is not a working prototype... No reactions, links, triggers, transitions, animations or native prototype connections are attached." Actions on board 08 are **intended destinations only**; Phase 2 requirement 2.2 is what makes navigation mandatory. "Search, chips and sort → filter the current list in a future build. No list behavior exists here." (Phase 2 §2.5 still requires dynamic lists + validation + feedback; in-memory filtering on mock data is allowed but is **not** proof of anything beyond UI.) "Future implementation notes: Production work must add permission checks, validation, stock locking, barcode scanning, live maps, secure proof capture, audit trails and payment reconciliation." — **out of scope for Phase 2 (no backend)**; validation + visual feedback **are** in scope.
- **Screens = approved design:** match layout, spacing, colors, icons, images.
- **Order status path (Phase 1 §2.3):** `Submitted → Prepared → Dispatched → Delivered or Problem Reported`. Figma status chips: `Confirmed`, `Picking`, `In transit`, `Delivered`, `Exception`, `Pending`. **Status includes text, never color alone.**
- **Cross-role order lifecycle (Figma board 07), order `#BS-261104-0842`, 04 Nov 2026:** PHARMACY order placed 09:15 · EGP 4,050 · 45 packs → WAREHOUSE packed 10:05 · 3 cartons · 8.4 kg → DISPATCH assigned 10:10 · CE-04 · SH-1104-27 → DRIVER proof captured 12:08 · signature & cash verified → PHARMACY delivered 12:08. Delivery proof closes the loop: same order updates to **Delivered** in pharmacy order history + tracking timeline.
- **Incoming receiving (screen 17) is a parallel replenishment process; it is not required for every pharmacy order.**
- **Shared access (not required steps):** notification **bell → 04 Notifications** from any role header; **Account → 05 Account & security**; **Sign out (05) → 02 Sign in**. Back arrow → previous screen in same role. Role navigation → dashboard, catalog / inventory / route, orders / deliveries, account.
- **Roles (4 workspaces, chosen in screen 03):** Pharmacy Manager; Warehouse or Hub Administrator; Logistics Dispatcher; Delivery Driver. Figma sample users: Dr. Mariam Adel (Al Shifa Pharmacy, `mariam.adel@alshifa.example`, pharmacy); Omar Mostafa (El Obour distribution hub, warehouse); Salma Nabil (Cairo fleet control, dispatcher); Ahmed Hassan (CAI-214 · Cairo East, driver).
- **Design system (Figma board 06, verbatim values):**
  - **Brand palette:** Navy `#071329`, Dark Blue `#102B55`, Primary Blue `#2457A7`, Bright Blue `#2878D0`, Cyan `#36A9E1`, White `#FFFFFF`, Light Background `#F4F7FB`. Screen background `#F4F7FB`.
  - **Font:** **Inter throughout** (original logo pixels · proportional crop · do not redraw logo).
  - **Type scale:** 32 Display/700 · 24 Hero lead/700 · 22 Screen title/600 · 16 Section heading/600 · 14 Body & action/400–600 · 12 Data & metadata/400–600 · 10 Caption & status/500–600. Line height 140%. Sentence case. Use 10 px **only** for metadata; **14 px main body**. Currency `EGP 4,050.00`.
  - **Spacing scale (px):** 4 · 8 · 12 · 16 · 20 · 24 · 32. **Radius:** 8 · 12 · 16 · 20. **Elevation:** Level 0 workspace/no shadow; Level 1 `0,3 / 12`, 4% navy.
  - **20 px screen inset · 14 px content gap · 48 px actions · 44 px search · 68 px navigation.**
  - **Actions & states:** default/primary; secondary; pressed; disabled. Bottom nav **68 px**, icon + label. Pharmacy bottom nav: **Home · Catalog · Orders · Account**. (Other roles use same 4-slot recipe with role-specific destinations; exact tab lists are **[Q7]**.)
  - **Inputs & search:** default + focused states; "Enter a valid shipment reference." style helper/error. **Reusable components:** buttons, fields, cards, lists, status chips, navigation. **KPI & tables:** readable stacked rows; quantities exclude reserved stock; dates day-month-year; available/reserved; earliest expiry; period + unit + metric label; no decorative 3D/unlabelled data.
  - **Data conventions:** data illustrative, not real; currency **EGP**; time **Cairo local (UTC+2)**. App name **BERSHAMA**.
- **Medicine card order:** photo → medicine → dosage → availability → EGP unit price. **Order card:** identity, status, next action.
- **2.1 Screens Implementation [6 pts]:** all screens from Phase 1 user flow built; match approved design (layout, spacing, colors, icons, images).
- **2.2 Navigation & User Flow [3 pts]:** every screen-to-screen transition in Phase 1 flow diagram works (Navigator / named routes / go_router), incl. back navigation + any bottom nav bar / tabs / drawer. **All navigation edges in Appendix B are acceptance tests.**
- **2.3 Design System in Code [2 pts]:** Phase 1 palette + typography scale defined **once** in `ThemeData` (`ColorScheme`, `TextTheme`) + constants files; **no hard-coded colors or font sizes scattered across screens.**
- **2.4 Reusable Widgets [2 pts]:** repeated UI elements (buttons, cards, text fields, list items, app bars) extracted into custom reusable widgets **with parameters.**
- **2.5 Mock Data & Interactions [2 pts]:** **Dart model classes** with local dummy data lists; lists/grids built dynamically (`ListView.builder` / `GridView.builder`); **forms with UI validation**; buttons give **visual feedback (SnackBar, dialog, state change)** instead of calling an API.
- **2.6 Assets & Responsiveness [1 pt]:** images, icons, fonts registered in `pubspec.yaml`; app works on different screen sizes with **no overflow errors.**
- **Part 1 [4 pts]:** **1.1** short app summary (from P1) + changelog of changes to requirements/screens/design system after P1 feedback [1]; **1.2** `lib/` folder tree + short explanation per folder (screens, widgets, models, data, theme, routes) [1]; **1.3** table each design screen → Flutter file/widget → route name + **side-by-side screenshot (design vs running app) for every screen** [1.5]; **1.4** table every team member (name & ID) + screens/widgets/features implemented [0.5].
- **B.1 Clean Code & Architecture [1.5]:** feature-first or layered folder structure; consistent Dart naming; const constructors; small focused widgets; **`flutter analyze` with zero warnings.**
- **B.2 Git & GitHub Workflow [1.5]:** one shared GitHub repo; meaningful commits from every member; **feature branches / pull requests**; README (app description, screenshots, how to run).
- **B.3 UI Polish & UX Details [1]:** smooth animations/transitions (**Hero, AnimatedContainer, page transitions**); **splash screen & custom app icon**; **light/dark theme**; **empty / loading / error state** screens.
- **B.4 Ready for Backend [1]:** simple state management (**`setState` used correctly, Provider or Cubit**); **separate data / repository layer** serving mock data so APIs can be plugged in later without rewriting UI.
- **Submission:** **PDF per group `Group[No]_Phase2.pdf`** via Platform/Link **[Q8]**; include all member names + IDs + sections 1.1–1.4. Flutter project as **public GitHub repo link (written in PDF)** OR `Group[No]_Phase2.zip`; **`flutter clean`** before zipping; **do not include `build/`.** Optional 1–3 min screen recording or APK. **No APIs in submission.**
- **Individual discussion (every member, despite group submission):** every member runs app + walks through **screens they implemented (per 1.4)**; explains own code; answers questions on **project structure, theme, navigation**; **may be asked to make a small live change**; grade per member. Every member must have own commits (B.2) + own code they can explain.
- **Deadline: Saturday 12.00 PM** **[Q8 — confirm which Saturday + timezone + platform/link + group number]**.
- **App name spelling: Bershama** **[Q3 RESOLVED by user]** (matches Phase 1 + Figma + repo `bershama`).
- **No absolute machine paths in committed files** (environment rule); relative paths or `$HOME`/`$PROJECT_ROOT`. No secrets.

## Review Focus

Five input classes / failure modes the spec implies but no task's tests exercise; one line each, most likely first; each line's test is added to the owning task.

1. **Small screen / narrow width (320 px) + large screen + landscape + text scale:** no overflow (`RenderFlex` overflow, `overflow: TextOverflow.ellipsis` where needed); 20 px inset kept; `Wrap`/scrollable; test inside `test/` + manual `flutter run` on two sizes; requirement 2.6. → **T27** adds per-screen no-overflow smoke tests at 320×480 and 800×600; **T29** runs `flutter analyze`.
2. **Empty list + empty search/filter result + empty orders/notifications:** render `EmptyState`, never crash on empty `ListView.builder`; restoring filter restores list. → **T13** ships `EmptyState`; **T15/T20** add tests for empty catalog + no search match; **T16** empty-orders test; **T10** empty-notifications test.
3. **Invalid / boundary form input:** empty required field; malformed email; password too short; quantity `0`, negative, non-numeric, larger than available; missing address/slot; unknown shipment reference; signed-out vs signed-in; submitting twice. Form shows inline error + blocks submit; never mutates mock data. → **T9** (sign-in), **T19** (checkout + quantity), **T23/T24** (warehouse), **T26** (proof-of-delivery) add validation tests. (Note: Figma says stock "quantities exclude reserved stock"; Phase 2 has no backend stock locking — do not imply reservation.)
4. **Rapid / repeated taps on state-changing buttons (double-tap "Place order", "Confirm assignment", "Confirm receipt", quantity +/-, "Add to cart"):** idempotent feedback; order not duplicated; quantity can't go below 1; button disabled while handling; exactly one SnackBar. → **T13/T19/T25/T26** add "tap twice → single effect" tests.
5. **Missing asset + slow async state (B.3 loading):** image `errorBuilder` fallback; no crash when asset missing; loading/empty/error states shown (`AppLoading`, `AppError`, `EmptyState`); screens never white-screen. → **T13** reusable states; **T28** verifies every registered asset exists; **T12/T15** exercise loading→loaded→error path on repository stubs.

---

## File Structure

App root: `bershama_mobile/` in a **new separate repo** (Phase 2 submission needs its own public repo/zip) **[Q4 RESOLVED by user: separate one]**. Everything under `lib/` is hand-written; generated `*.g.dart` (if any) excluded.

```
bershama_mobile/
├── pubspec.yaml                     # name bershama_mobile; assets + fonts registered
├── analysis_options.yaml            # flutter_lints; strict; zero-warning gate
├── README.md                        # app description, screenshots, how to run
├── assets/
│   ├── fonts/Inter-*.ttf            # Inter Regular/SemiBold/Bold (+ weights used)
│   ├── images/                      # medicine + logo + splash + placeholders
│   └── icons/                       # custom icons (if not using package icons)
└── lib/
    ├── main.dart                    # runApp, providers, MaterialApp, theme, routes
    ├── app.dart                     # BershamaApp widget
    ├── core/
    │   ├── theme/
    │   │   ├── app_colors.dart      # ALL colors (no hard-coded colors elsewhere)
    │   │   ├── app_typography.dart  # Inter TextTheme scale (no hard-coded sizes)
    │   │   ├── app_spacing.dart     # 4/8/12/16/20/24/32; inset 20; gap 14; action 48; search 44; nav 68
    │   │   ├── app_radius.dart      # 8/12/16/20
    │   │   ├── app_theme.dart       # light + dark ThemeData; ColorScheme; elevation
    │   │   └── app_shadows.dart     # Level 0/Level 1
    │   ├── constants/               # app strings, asset paths, route arg keys
    │   ├── widgets/                 # reusable widgets (see Task T13 list)
    │   └── routes/
    │       ├── app_routes.dart      # route name constants (single source)
    │       └── app_router.dart     # routes map + onGenerateRoute + arg plumbing
    ├── data/                        # MOCK layer (B.4) — swap for API impls later
    │   ├── mock/                    # static dummy lists (medicines, batches, orders, ...)
    │   └── repositories/            # MedicineRepository, OrderRepository, ... (no http/db)
    ├── models/                      # Dart classes (see Task T12 list); enums
    ├── state/                       # Provider ChangeNotifiers: Cart, Session, Orders, ThemeMode
    └── features/
        ├── common/                  # 01-05 screens
        ├── pharmacy/                # 06-13 screens
        ├── warehouse/               # 14-19 screens
        ├── dispatcher/              # 20-24 screens
        └── driver/                  # 25-30 screens
test/
├── theme_test.dart
├── routes_test.dart
├── widget/..._screen_test.dart      # per screen smoke + no-overflow
└── data/..._repository_test.dart
```

**Screen → file → route mapping (single source; feeds Part-1 §1.3; Figma id on Page `0:1`).** Frame names in Figma are exactly `NN Group · NN Name`.

| # | Figma screen (exact frame name) | Figma node id | Flutter file | Route name |
|---|---|---|---|---|
| 01 | `01 Common · 01 Branded splash` (Figma frame `Frame 1`, no text; full-screen image `Neon Capsule Pharma Loading Screen 1`, imageRef `df0019d0e4ba8672f051c32a60533dbad23a928d`) **[Q5]** | `18:4` | `lib/features/common/splash_screen.dart` | `/splash` |
| 02 | `01 Common · 02 Sign in` | `11:11507` | `lib/features/common/sign_in_screen.dart` | `/sign-in` |
| 03 | `01 Common · 03 Role selection` | `11:11552` | `lib/features/common/role_selection_screen.dart` | `/role-selection` |
| 04 | `01 Common · 04 Notifications` | `11:11613` | `lib/features/common/notifications_screen.dart` | `/notifications` |
| 05 | `01 Common · 05 Account and security` | `11:11698` | `lib/features/common/account_security_screen.dart` | `/account` |
| 06 | `02 Pharmacy · 06 Dashboard` | `11:11789` | `lib/features/pharmacy/pharmacy_dashboard_screen.dart` | `/pharmacy/dashboard` |
| 07 | `02 Pharmacy · 07 Medicine catalog` | `11:11867` | `lib/features/pharmacy/medicine_catalog_screen.dart` | `/pharmacy/catalog` |
| 08 | `02 Pharmacy · 08 Medicine detail` | `11:11951` | `lib/features/pharmacy/medicine_detail_screen.dart` | `/pharmacy/medicine-detail` |
| 09 | `02 Pharmacy · 09 Cart` | `11:12008` | `lib/features/pharmacy/cart_screen.dart` | `/pharmacy/cart` |
| 10 | `02 Pharmacy · 10 Checkout` | `11:12072` | `lib/features/pharmacy/checkout_screen.dart` | `/pharmacy/checkout` |
| 11 | `02 Pharmacy · 11 Order confirmation` | `11:12134` | `lib/features/pharmacy/order_confirmation_screen.dart` | `/pharmacy/order-confirmation` |
| 12 | `02 Pharmacy · 12 Order list` | `11:12201` | `lib/features/pharmacy/order_list_screen.dart` | `/pharmacy/orders` |
| 13 | `02 Pharmacy · 13 Order and tracking` | `11:12285` | `lib/features/pharmacy/order_tracking_screen.dart` | `/pharmacy/order-tracking` |
| 14 | `03 Warehouse · 14 Operational dashboard` | `11:12383` | `lib/features/warehouse/warehouse_dashboard_screen.dart` | `/warehouse/dashboard` |
| 15 | `03 Warehouse · 15 Inventory` | `11:12493` | `lib/features/warehouse/inventory_screen.dart` | `/warehouse/inventory` |
| 16 | `03 Warehouse · 16 Batch and FEFO` | `11:12587` | `lib/features/warehouse/batch_fefo_screen.dart` | `/warehouse/batch-fefo` |
| 17 | `03 Warehouse · 17 Incoming receiving` | `11:12657` | `lib/features/warehouse/incoming_receiving_screen.dart` | `/warehouse/incoming-receiving` |
| 18 | `03 Warehouse · 18 Pick and pack` | `11:12738` | `lib/features/warehouse/pick_pack_screen.dart` | `/warehouse/pick-pack` |
| 19 | `03 Warehouse · 19 Dispatch-ready confirmation` | `11:12831` | `lib/features/warehouse/dispatch_ready_screen.dart` | `/warehouse/dispatch-ready` |
| 20 | `04 Dispatcher · 20 Fleet control` | `11:12912` | `lib/features/dispatcher/fleet_control_screen.dart` | `/dispatcher/fleet` |
| 21 | `04 Dispatcher · 21 Assignment queue` | `11:13016` | `lib/features/dispatcher/assignment_queue_screen.dart` | `/dispatcher/queue` |
| 22 | `04 Dispatcher · 22 Shipment assignment` | `11:13095` | `lib/features/dispatcher/shipment_assignment_screen.dart` | `/dispatcher/assignment` |
| 23 | `04 Dispatcher · 23 Route plan` | `11:13172` | `lib/features/dispatcher/route_plan_screen.dart` | `/dispatcher/route-plan` |
| 24 | `04 Dispatcher · 24 Shipment monitoring` | `11:13273` | `lib/features/dispatcher/shipment_monitoring_screen.dart` | `/dispatcher/monitoring` |
| 25 | `05 Driver · 25 Today dashboard` | `11:13337` | `lib/features/driver/driver_dashboard_screen.dart` | `/driver/dashboard` |
| 26 | `05 Driver · 26 Assigned route` | `11:13413` | `lib/features/driver/assigned_route_screen.dart` | `/driver/route` |
| 27 | `05 Driver · 27 Current stop` | `11:13522` | `lib/features/driver/current_stop_screen.dart` | `/driver/current-stop` |
| 28 | `05 Driver · 28 Delivery details` | `11:13609` | `lib/features/driver/delivery_details_screen.dart` | `/driver/delivery-details` |
| 29 | `05 Driver · 29 Proof of delivery` | `11:13680` | `lib/features/driver/proof_of_delivery_screen.dart` | `/driver/proof-of-delivery` |
| 30 | `05 Driver · 30 Completed receipt` | `11:13744` | `lib/features/driver/completed_receipt_screen.dart` | `/driver/completed-receipt` |

**Non-screen Figma boards (reference only, NOT Flutter screens):** `06 Design System · BERSHAMA foundations and patterns` `11:13823`; `07 User Flow · Role journeys and order lifecycle` `11:14116`; `08 Interactive Prototype · Static interaction handoff` `11:14320`. Navigation edges transcribed in **Appendix B**.

**Bottom nav per role (4 slots, 68 px, icon+label).** Pharmacy pinned by Figma: Home `/pharmacy/dashboard`, Catalog `/pharmacy/catalog`, Orders `/pharmacy/orders`, Account `/account`. Others are chosen defaults **[Q7]**: Warehouse Dashboard `/warehouse/dashboard`, Inventory `/warehouse/inventory`, Receiving `/warehouse/incoming-receiving`, Account `/account`; Dispatcher Fleet `/dispatcher/fleet`, Queue `/dispatcher/queue`, Monitoring `/dispatcher/monitoring`, Account `/account`; Driver Today `/driver/dashboard`, Route `/driver/route`, Stop `/driver/current-stop`, Account `/account`. Notifications reachable from header bell on every role. **04/05 are shared, not required steps.**

**Tech choices (no ambiguity):** `provider` (ChangeNotifier); named routes (no route package beyond Flutter SDK; `onGenerateRoute` for id args); `intl`/manual `NumberFormat`-style EGP formatting `EGP 4,050.00`; Inter bundled TTFs (offline-safe); **no `google_fonts`** runtime download.

---

## Tasks

Order = dependency order. `TDD` steps per superpowers skill. Each task = self-contained, independently reviewable, one commit. Verification commands: `flutter analyze`, `flutter test`, `flutter run`. Suggested assignment for **8 members** in **Appendix C** **[Q1 RESOLVED: Rana dropped; 8 active listed]**.

### T1 — Project scaffolding & repo hygiene
- Create `bershama_mobile` (`flutter create --org com.bershama --project-name bershama_mobile`); **no backend code**; delete sample `test/widget_test.dart` counter test; `.gitignore` (ignores `build/`, `.dart_tool/`, `ios/android build`, `*.iml`, `.env*`); `analysis_options.yaml` (`flutter_lints`, `strict-casts`, `strict-inference`, `strict-raw-types`, `avoid_print`); `README.md` skeleton.
- [ ] Create app; `flutter analyze` clean; `flutter test` passes (empty).
- [ ] `pubspec.yaml` placeholders for `provider`, fonts `Inter`, `assets/images/`, `assets/icons/`, `assets/fonts/` (empty dirs with `.gitkeep`).
- [ ] Commit on `main`; create `.github/PULL_REQUEST_TEMPLATE.md`. Verify `flutter run` boots a blank screen.

### T2 — Design system in code (2.3 + B.1)
Files: `core/theme/app_colors.dart`, `app_typography.dart`, `app_spacing.dart`, `app_radius.dart`, `app_shadows.dart`, `app_theme.dart`.
- [ ] `AppColors`: `navy #071329`, `darkBlue #102B55`, `primaryBlue #2457A7`, `brightBlue #2878D0`, `cyan #36A9E1`, `white #FFFFFF`, `lightBackground #F4F7FB`, status `confirmed/picking/inTransit/delivered/exception/pending`, success/warning/error/disabled; `AppSpacing` 4/8/12/16/20/24/32 + `screenInset=20`, `contentGap=14`, `actionHeight=48`, `searchHeight=44`, `navHeight=68`; `AppRadius` 8/12/16/20; shadow Level0/Level1.
- [ ] `AppTypography`: Inter `TextTheme` — display 32/700, heroLead 24/700, screenTitle 22/600, sectionHeading 16/600, body 14/400–600, data 12/400–600, caption 10/500–600, height 1.4.
- [ ] `AppTheme.light()` + `AppTheme.dark()` returning `ThemeData(colorScheme, textTheme, ...)`, reusing constants; **no hard-coded colors/sizes in screens**. `grep -r 'Color(0x' lib/features lib/core/widgets` returns nothing outside `app_colors.dart`. Widget test asserts `Theme.of(context).textTheme` + `ColorScheme` values.

### T3 — Routing & navigation scaffolding (2.2)
Files: `core/routes/app_routes.dart`, `app_router.dart`; `app.dart`.
- [ ] `AppRoutes` constants for all 30 routes (table above); `AppRouter.routes` + `onGenerateRoute` (medicine id, order id args); unknown route → 404 screen; `Navigator.pushNamed`/`pushReplacementNamed`; back nav preserved; `routes_test.dart` asserts every route resolves + args passed.
- [ ] Per-role shell with **4-slot bottom nav (68 px)**; `AppAppBar` with **notification bell → `/notifications`**; Account → `/account`. **Appendix B edges are acceptance tests.**

### T4 — Models (2.5)
`models/*.dart`, one class per file; `enum`s; `const` constructors; `copyWith`; `==/hashCode`. No backend.
- [ ] `Medicine`(id, name, dosage, sku, bin, photoAsset, unitPriceEgp, availablePacks, reservedPacks, earliestExpiry, batchInfo, requiresFefo...), `Batch`(id, medicineId, lot, expiry, qtyOnHand, qtyReserved, fefoEligible...), `CartItem`(medicine, packs), `OrderItem`, `Order`(id `#BS-...`, status, items, totalEgp, createdAt, timeline...), `OrderStatus`, `OrderLifecycleStep`, `Shipment`(id `SH-...`, orderId, cartons, weightKg, cod...), `DeliveryStop`, `ProofOfDelivery`, `Driver`, `Vehicle`, `RoutePlan`, `AppNotification`, `AppUser`, `Role`, `Address`, `DeliverySlot`, `StockAdjustment`, `ReceivingLine`, `PickLine`.
- [ ] Shared constants: order `#BS-261104-0842`, totals `EGP 4,050.00`, manifest `45 packs / 3 cartons / 8.4 kg`, shipment `SH-1104-27`, PO `IN-261104-18` `900 packs`, route `CE-04`, staging `D-02`, vehicle `CAI-214`, COD `EGP 4,050`, medicine `Panadol Advance` `500 mg · 24 tablets` `PND-500-24` bin `A-03-02` `1,280 / 240 packs` expiry `31 Aug 2028` `EGP 42.00`, demo users (above), timestamps `04 Nov 2026`, currency EGP, UTC+2. Unit tests.

### T5 — Mock data + repository layer (2.5 + B.4)
`data/mock/*.dart`, `data/repositories/*.dart`.
- [ ] Repositories `MedicineRepository`, `BatchRepository`, `OrderRepository`, `ShipmentRepository`, `DispatchRepository`, `DriverRepository`, `NotificationRepository`, `UserRepository`, `ReceivingRepository` — `Future<...>` async API + `List` mocks; **no `http/dio/Firebase/sqflite`**; data reused across roles (same order/statuses in pharmacy + warehouse + dispatcher + driver; cross-role lifecycle from board 07).
- [ ] Static mock lists long enough to scroll (≥8 medicines, ≥6 orders, ≥8 notifications, ≥4 vehicles, ≥3 stops...); `Loading/Empty/Error` reachable; repository tests. **API-pluggable seam documented** (swap impl, no UI rewrite).

### T6 — State management (B.4)
`state/*.dart`.
- [ ] `SessionNotifier`(signed-in user, role, themeMode, sign-in/out), `CartNotifier`(add/remove/edit qty, totals, clear), `OrdersNotifier`(list; `placeOrder` appends in-memory; `advanceStatus`; SnackBar triggers at call sites). `ChangeNotifierProvider`s in `app.dart`; `setState` only for screen-local. No `setState` on repositories. Unit tests (no UI).

### T7 — Reusable widgets (2.4 + B.1 + B.3 states)
`core/widgets/*.dart`. (Exact widget names = contract for tasks.)
- [ ] `AppButton`(label, variant primary/secondary, onPressed null→disabled, loading, **48 px**), `AppCard`, `AppTextField`(label, hint, error, obscure, keyboard, validator), `AppSearchBar`(**44 px**, `onChanged`, clear), `AppFilterChip`, `AppAppBar`, `AppBottomNav`, `StatusChip`(text+color, never color-only), `MedicineCard`(photo→name→dosage→availability→EGP; tap→08), `OrderCard`(identity+status+next action; tap→13/order), `KpiCard`, `ListTile`-style `AppListTile`, `EmptyState`, `AppLoading`, `AppError`, `HeroImage`, `QuantityStepper`(min 1, max, +/-, edit), `SnackBar` helper `showAppSnackBar`, `ConfirmDialog`, `PageTransitions`, `AnimatedContainer` usage, `AppLogo`(original pixels, proportional crop), `SignaturePad`/`SignatureConfirm` (UI-only mock; no secure capture), `ProofTile`, `RouteStopTile`, `VehicleCard`, `NotificationTile`. **grep shows no duplicated button/card/field across `features/`.**

### T8 — Theme mode light/dark + splash + app icon (B.3 + 2.6)
- [ ] `ThemeMode` toggle in `/account` (+ default light; dark tested); **splash screen** + native splash; **custom app icon** (flutter_launcher_icons or manual `mipmap`/`Assets.xcassets`; not default Flutter icon); register all assets in `pubspec.yaml`; verify files exist.

### T9 — Screen 01 splash → 02 sign-in → 03 role selection (Common; 2.1 + 2.2)
Files per table. 
- [ ] **01 `/splash`**: branded splash (original logo, no redraw), `Continue` → `/sign-in` (board 08 `01 · Splash → 02`); smooth transition; **[Q5]** asset source.
- [ ] **02 `/sign-in`**: `AppTextField` work email + password; **form validation** (non-empty; valid email; password ≥6); `Sign in securely` → `/role-selection`; **mock/demo auth, no backend** **[Q6 RESOLVED: demo mode — show roles]**; **demo accounts per role pre-filled** (user may also enter any valid input); `Demo` shortcut → `/role-selection`; signed-in demo account label; **Sign out (from 05) → `/sign-in`**.
- [ ] **03 `/role-selection`**: `Continue as chosen role`, 4 workspaces; routing to correct dashboard `/pharmacy/dashboard` `/warehouse/dashboard` `/dispatcher/fleet` `/driver/dashboard`; demo user per role; **shared access note** (04/05 from any role).
- **[Q2 RESOLVED by user]** strict **30-screen Figma set**; **no added language screen**. (User note: flag any missing pages for later consideration; build strict pages now. Phase-1 "language choice" vs Figma gap is a potential missing page — listed in Open questions.)

### T10 — Screen 04 Notifications (common; shared)
`/notifications`; list `ListView.builder`, read/unread chips, empty state, `mark read`→SnackBar; from **any role header bell**; `AppNotification` mock. 

### T11 — Screen 05 Account & security (common; shared)
`/account`; profile (role user), security placeholders, **theme toggle (B.3)**, **Sign out → `/sign-in`**; from Account tab; `EmptyState`/`AppLoading`. **[P1 role reqs recap: nothing new.]**

### Pharmacy lane (T12–T19) — role `Pharmacy Manager`, base `/pharmacy`
Screens 06–13; bottom nav Home/Catalog/Orders/Account; bell→04; back→previous; match Figma node ids above.

### T12 — Screen 06 Pharmacy dashboard
`/pharmacy/dashboard`; supply + incoming orders KPIs; `Explore medicine catalog`→07; nav; `AppLoading`/`EmptyState`/`AppError`. 

### T13 — Screen 07 Medicine catalog
`/pharmacy/catalog`; searchable `ListView.builder` (name/SKU; **in-memory filter on mock**); filters/sort chips; `Select medicine`→08; `View cart · 45 packs`→09; add→cart; `MedicineCard`; **Hero** image →08; empty + no-match + loading + error; responsive grid `GridView.builder`. Board-08 note + Figma "filtering future" reconciled: Phase-2 §2.5 + P1 "search" → implement in-memory filter; no backend. 

### T14 — Screen 08 Medicine detail
`/pharmacy/medicine-detail`; dosage, FEFO/batch info, availability, EGP; `Add N packs · EGP X`→09 (Figma `Add 20 packs · EGP 840`); `QuantityStepper`; **Hero**; back→07. 

### T15 — Screen 09 Cart
`/pharmacy/cart`; `ListView.builder`; edit quantities (min 1), remove, totals `EGP 4,050.00`; empty cart `EmptyState`; `Continue to checkout`→10; SnackBar; **double-tap safe**. 

### T16 — Screen 10 Checkout
`/pharmacy/checkout`; **form + validation** (address, recipient, slot, COD/EGP `Cash on delivery`, order notes optional); total `EGP 4,050`; `Place order · EGP 4,050`→11 **once**; `OrdersNotifier.placeOrder`. 

### T17 — Screen 11 Order confirmation
`/pharmacy/order-confirmation`; order `#BS-261104-0842` created; `View order details`→13 (**not 12**, per board 08); manifest `45 packs / 3 cartons / 8.4 kg`; COD `EGP 4,050`; next `PHARMACY order placed`. 

### T18 — Screen 12 Order list
`/pharmacy/orders`; `ListView.builder`; filters by status; `Track delivery`→13; `OrderCard`; empty + loading + error; Orders tab. 

### T19 — Screen 13 Order & tracking
`/pharmacy/order-tracking`; lifecycle `Submitted→Prepared→Dispatched→Delivered|Problem Reported` + Figma chips; courier, ETA `12:15`, milestones; same order updated after proof (Delivered `04 Nov 12:08`, receipt); **reads same `OrderRepository`.** 

### Warehouse lane (T20–T25) — `Warehouse or Hub Administrator`, base `/warehouse`

### T20 — Screen 14 Operational dashboard
`/warehouse/dashboard`; KPIs `Orders to pick 18`, `6 priority orders`, `Cargo temperature 21.4°C within 15–25°C`, etc.; prioritize receiving + picking; **Inventory nav→15**; **Receive `IN-261104-18`→17** (`Receive IN-261104-18`); nav; states. 

### T21 — Screen 15 Inventory
`/warehouse/inventory`; search stock (medicine, SKU, batch, expiry; **in-memory**); available vs reserved (`1,280 / 240 packs`, exclude reserved); `Select batch record`→16; stacked rows; states. 

### T22 — Screen 16 Batch & FEFO
`/warehouse/batch-fefo`; batches; earliest expiry `31 Aug 2028`; **FEFO `Allocate earliest eligible expiry`**; **FEFO selection for order prep**; `Allocate FEFO batch`→18; `Confirm available quantities`; update stock adjustment + preparation status (**in-memory, no DB**); SnackBar. *(P1: update stock adjustments; select available batches expiry priority.)* 

### T23 — Screen 17 Incoming receiving
`/warehouse/incoming-receiving`; separate replenishment flow; PO `IN-261104-18`, `900 packs`, receiving lines; **form + validation** received qty vs ordered; mark received → in-memory; **not required for every pharmacy order**; states. 

### T24 — Screen 18 Pick & pack
`/warehouse/pick-pack`; pick lines (`Scan 45 packs; seal 3 cartons` — **no real barcode scanning; static pick list + checkbox + validation**); `Complete packing`→19; **scan placeholder**; SnackBar; `PickLine`. 

### T25 — Screen 19 Dispatch-ready confirmation
`/warehouse/dispatch-ready`; `SH-1104-27 → staging D-02`; `3 cartons / 8.4 kg`; `Send to dispatch queue`→21 (**dispatcher screen**); SnackBar; in-memory status. 

### Dispatcher lane (T26–T30) — `Logistics Dispatcher`, base `/dispatcher`

### T26 — Screen 20 Fleet control
`/dispatcher/fleet`; vehicles `CAI-214`, service status, exceptions; cargo temp `21.4°C`; `Deliveries nav→21`; `Courier call / telemetry` **static contact/sensor states**; states. 

### T27 — Screen 21 Assignment queue
`/dispatcher/queue`; submitted/dispatch-ready orders; `Select SH-1104-27 / order #0842`; `Assign shipment`→22; **monitor delayed orders**; **in-memory reassign**; empty + loading + error. 

### T28 — Screen 22 Shipment assignment
`/dispatcher/assignment`; choose driver + delivery run (`Ahmed Hassan / CAI-214`); **form + validation**; `Confirm assignment`→23 (`ConfirmAssignment`); **once**; SnackBar; P1 update assignments on problem. 

### T29 — Screen 23 Route plan
`/dispatcher/route-plan`; `Release CE-04 / Cairo East`; stops order `3 stops / 47 km planned`; `Release route to driver`→24; **no live maps** (static); SnackBar. 

### T30 — Screen 24 Shipment monitoring
`/dispatcher/monitoring`; `ETA 12:15`, `cargo 21.4°C`, `PHARMACY→…→Delivered`; `Courier call / telemetry` static; `RoutePlan`; shared order `#BS-261104-0842`; states. 

### Driver lane (T31–T36) — `Delivery Driver`, base `/driver`

### T31 — Screen 25 Today dashboard
`/driver/dashboard`; next stop, COD summary, `CAI-214 · Cairo East`; `Open current stop`→27; `View route`→26; nav; states. 

### T32 — Screen 26 Assigned route
`/driver/route`; `3 stops / 47 km planned`; stop sequence `ListView.builder`; current + remaining; **no live maps**; `Continue to next stop`→26 after 30; states. 

### T33 — Screen 27 Current stop
`/driver/current-stop`; navigation overview / `Al Shifa Pharmacy`; recipient info; `I've arrived`→28; back→25/26. 

### T34 — Screen 28 Delivery details
`/driver/delivery-details`; verify recipient, manifest (`45 packs / 3 cartons / 8.4 kg`), cash (`COD EGP 4,050`); `Collect proof of delivery`→29; **form + validation**; mark problem → `Exception`/`Problem Reported` + SnackBar (**in-memory; no audit trail**). *(P1: open recipient info; update stop status; mark delivered or record problem.)* 

### T35 — Screen 29 Proof of delivery
`/driver/proof-of-delivery`; `Signature + seals + EGP 4,050`; signature **UI mock** (`SignaturePad`/confirm; no secure capture); `Confirm delivery & cash`→30 **once**; cash verified; `ProofOfDelivery`; SnackBar. 

### T36 — Screen 30 Completed receipt
`/driver/completed-receipt`; `Delivered 12:08 / next stop`; receipt; status → `Delivered`; **same order updates pharmacy history + tracking**; `Continue to next stop`→26. 

### Polish & verification (T37–T40)

### T37 — Animations & transitions (B.3)
`Hero`, `AnimatedContainer`, page `PageRouteBuilder` transitions, `SnackBar`s, splash; respect reduced-motion; no overflow; test.

### T38 — Empty / loading / error states + responsiveness (B.3 + 2.6 + Review Focus)
`EmptyState`, `AppLoading`, `AppError` everywhere lists load; `errorBuilder` images; **no overflow at 320×480 / 800×600 / text scale 1.5**; 20 px inset; `flutter test` per-screen smoke at two sizes; `flutter analyze` zero warnings. 

### T39 — `flutter analyze` zero warnings + `flutter test` green + `flutter build` (B.1)
`dart format`; `flutter analyze` **0 issues**; `flutter test` **all pass**; `flutter build apk`/`appbundle` or `flutter build ios` (here: `flutter build apk`); no `print`. 

### T40 — Git workflow (B.2)
Shared **public** repo; `main` protected; **feature branch + PR per task**; meaningful commits; **every member has own commits**; `flutter clean`; **no `build/`**; `.gitignore`; **README** (app description, screenshots, how to run `flutter pub get && flutter run`); **screenshots**. 

### Part 1 documentation (T41–T44) → produce `Group[No]_Phase2.pdf` content

### T41 — 1.1 Phase 1 Updates [1 pt]
Short app summary (Bershama; 4 roles; order flow; Figma source; P1 requirements recap); **changelog** of changes to requirements/screens/design system after P1 feedback; **justify** any deviation (e.g. **[Q7]** bottom-nav tabs; screen-01 asset **[Q5]**; spelling **[Q3]**). **[Q2 resolved]** strict 30-screen set; record any potential missing pages (language choice; splash asset). (Note: Phase 1 lists 9; **Rana dropped → 8 active [Q1 RESOLVED]**.) 

### T42 — 1.2 Project Structure [1 pt]
`lib/` tree + per-folder explanation (screens/features, widgets, models, data, theme, routes, state); exact output of `find lib`. 

### T43 — 1.3 Screens Mapping [1.5 pts]
Table for **all 30 screens**: design name + Figma node id + Flutter file + route + **side-by-side screenshot (design vs running app) for every screen**; screenshots saved under `docs/screenshots/`. **[Q5]** source design images (Figma export / figcract **[Q5b]**); app screenshots from `flutter run`. 

### T44 — 1.4 Team Task Distribution [0.5 pts]
Table: **every member name & ID**; screens/widgets/features implemented; match real commits; **[Q1 RESOLVED: 8 active below]**. Prepare **per-member individual-discussion checklist** (run app; walk screens; explain own code/structure/theme/navigation; be ready for small live change; own commits). 

### T45 — Submission packaging [per Phase 2]
`Group[No]_Phase2.pdf` (names+IDs+1.1–1.4); **public repo link** or `Group[No]_Phase2.zip`; `flutter clean`; **no `build/`**; optional 1–3 min recording/APK; submit **[Q8]**. 

---

## Self-Review

- **Spec coverage:** Phase 2 Part 1.1–1.4 → T41–T44; 2.1 → T9–T36 (all 30 screens, match Figma); 2.2 → T3 + Appendix B (all edges tested); 2.3 → T2; 2.4 → T7; 2.5 → T4+T5+T6+T13/T15/T16/T19/T22/T23/T24/T28/T34/T35+T38; 2.6 → T8+T38+T39; B.1 → T1+T7+T39; B.2 → T40; B.3 → T8+T37+T38; B.4 → T5+T6; submission → T45; individual discussion → T44. Phase 1 role reqs (P1 §2.1) mapped in Appendix A. **Gaps found:** language-choice conflict **[Q2 RESOLVED strict-30]** (potential missing page flagged); splash asset **[Q5]**; tab lists non-pharmacy **[Q7]**; app spelling **[Q3 RESOLVED Bershama]**; team **[Q1 RESOLVED Rana dropped, 8 active]**; repo **[Q4 RESOLVED separate]**; submission/deadline **[Q8]**. 
- **No "TBD"/unowned types.** Route names, file paths, widget names, model names, mock values, nav edges all specified. 
- **Type consistency:** `AppRoutes`, `AppTheme`, `AppColors`, `AppSpacing`, `AppRadius`, `StatusChip`, `MedicineCard`, `OrderCard`, `EmptyState`, `AppLoading`, `AppError`, `CartNotifier`, `OrdersNotifier`, `SessionNotifier`, `Order`, `OrderStatus`, `Medicine`, `Shipment`, `DeliveryStop`, `ProofOfDelivery` names used identically across tasks. 
- **Review Focus:** 5 lines; tests attached to T9/T10/T13/T15/T16/T19/T23/T24/T25/T26/T27. 
- **Proportion:** plan organizes tasks; no code bodies (Flutter UI; implementer writes). 

---

## Appendix A — Phase 1 requirements → screens (coverage)

**Pharmacy Manager (P1 §2.1.1):** browse/search catalog→07; price/batch/expiry/availability→07/08; add/edit qty/submit→08/09/10; order status→12/13. 
**Warehouse/Hub (§2.1.2):** search stock medicine/batch/expiry→15; confirm available qty + prepare→15/18; update stock adjustments + prep status→16/18/19; **FEFO** expiry priority→16. 
**Logistics Dispatcher (§2.1.3):** review submitted ready→21; assign drivers + runs→22/23; monitor progress + delayed→24; update assignments→22. 
**Delivery Driver (§2.1.4):** assigned list + stop sequence→25/26; recipient info + stop status→27/28; mark delivered or record problem→28/30 + exception; capture signature/PoD→29. 
**Order workflow (§2.2):** pharmacy submit→warehouse prepare→dispatch assign→driver deliver+confirm→pharmacy review = screens 09/10/11→14/18/19→22/23→28/29/30→13. **Order status (§2.3):** `Submitted→Prepared→Dispatched→Delivered|Problem Reported`. 
**Entry (§3.1.2):** splash→sign in→role→dashboard. **P1 says language choice; Figma has no language screen; [Q2 RESOLVED] strict 30-screen Figma set — potential missing page flagged, not added.** 

## Appendix B — Navigation edges (acceptance tests; Figma board 08 + 07)

Common: 01→02; 02→03; 03→`/{role}/dashboard|fleet`; **bell(any)→04**; **Account(any)→05**; 05 sign out→02; **back→previous in role**; role-nav→dashboard, catalog/inventory/route, orders/deliveries, account. 
Pharmacy: 06→07; 07→08; 08→09; 07→09; 09→10; 10→11; 11→13; 12→13; orders-tab→12. 
Warehouse: 14→15; 15→16; 14→17; 16→18; 18→19; **19→21**. 
Dispatcher: 20→21; 21→22; 22→23; 23→24. 
Driver: 25→27; 25→26; 27→28; 28→29; 29→30; 30→26. 
Cross-role: warehouse proof → `#BS-261104-0842` Delivered in pharmacy history+tracking. **No edges rely on Figma prototype links (none attached).**

## Appendix C — Suggested split for 8 members

**[Q1 RESOLVED]** **Rana Mohamed AhmedFouad (241008596) dropped; 8 active members** (from Phase 1). Pair per lane + shared infra + docs; every member owns ≥1 full screen for individual discussion + own commits. Balanced 8-way split (adjust freely):

| Member (name · ID) | Owns (tasks) | Screens |
|---|---|---|
| **Abdelrahman Hassanin Ahmed · 241008983** | T1,T2,T3,T8 (scaffolding/theme/routes/assets) + pairing | shared infra |
| **Eman Mahmoud Mohamed · 241009014** | T4,T5,T6 + T9,T10,T11 (common) | 01–05 |
| **Fatma Ahmed El Sayed · 241009202** | T12,T13,T14 | 06–08 |
| **Menna Mohamed Refaie · 241008958** | T15,T16,T17,T18,T19 | 09–13 |
| **Mohamed Sherif Mohamed · 241009390** | T20,T21,T22,T23 | 14–17 |
| **Taha Yasser Abdelrazek · 241009362** | T24,T25 + dispatcher T26,T27 | 18–21 |
| **Tasnim Arafat Abobakr · 241009305** | T28,T29,T30 + driver T31,T32 | 22–26 |
| **Zeinab Hesham Mohamed · 241008633** | T33,T34,T35,T36 + T37–T45 (polish/analyze/docs/submission) | 27–30 + docs |

One person is short (Rana dropped): fold `T37–T45` onto whoever finishes earliest, or split docs across all. **Confirm actual per-member assignments against real commits in §1.4.** 

---

## Open questions (need your answers; nothing below is guessed as fact)

1. **[Q1] RESOLVED — Rana Mohamed AhmedFouad (241008596) dropped; 8 active members** (Phase 1 lists 9; remove Rana → 8: **Abdelrahman Hassanin Ahmed 241008983; Eman Mahmoud Mohamed 241009014; Fatma Ahmed El Sayed 241009202; Menna Mohamed Refaie 241008958; Mohamed Sherif Mohamed 241009390; Taha Yasser Abdelrazek 241009362; Tasnim Arafat Abobakr 241009305; Zeinab Hesham Mohamed 241008633**). Used in **1.4** + individual discussion + commit split (Appendix C). *Confirm these 8 names/IDs are exactly your active roster.* 
2. **[Q2] RESOLVED — strict 30-screen Figma set.** Phase 1 §3.1.2 says entry = "Login, **language choice**, and routing to the correct role dashboard", but approved Figma has **30 screens, no language screen**. **User decision:** build strict Figma pages now; **flag potential missing pages** (e.g. a language-choice screen, and the screen-01 splash asset, see Q5) **for later consideration**. Not added now; nothing to justify in 1.1 unless added later. 
3. **[Q3] RESOLVED — app name: Bershama** (matches Phase 1 + Figma + repo). 
4. **[Q4] RESOLVED — new separate Flutter app/repo** (separate one), not inside `github.com/lonelyb0y/bershama`. *Confirm repo name e.g. `bershama-mobile`.* (This plan file stays in the source repo.) 
5. **[Q5] Screen 01 + assets:** Figma screen **01 Branded splash** isn't a named `01 Common · 01 …` frame; node `18:4` "Frame 1" holds only a full-screen **image** `Neon Capsule Pharma Loading Screen 1` (imageRef `df0019d0e4ba8672f051c32a60533dbad23a928d`, 350×758) whose name says **"Neon Capsule Pharma"**, not Bershama. (a) Is that image really your branded splash, or is splash asset missing? (b) Provide original **logo** (proportional crop, no redraw) + **Inter TTFs** + per-medicine **photos**. 
5b. **[Q5b] "figcract":** what is it / which command exports per-screen PNGs + design tokens + a screenshot pipeline? I read Figma via API but **cannot render/see images** in this environment; **design-side screenshots for 1.3** need your export. 
6. **[Q6] RESOLVED — demo mode.** No backend; **show the roles** (screen 03); **demo accounts per role** pre-filled + `Demo` shortcut; **form validation still on**; any **valid email + password ≥6** accepted; then role selection. *If you want fixed demo credentials, give them; otherwise pre-filled demo accounts used.* 
7. **[Q7] Bottom-nav tabs:** Figma **pins pharmacy** (Home/Catalog/Orders/Account); board says other roles use same 4-slot recipe with role-specific destinations but doesn't list them. Confirm my defaults (Warehouse: Dashboard/Inventory/Receiving/Account; Dispatcher: Fleet/Queue/Monitoring/Account; Driver: Today/Route/Stop/Account) or give exact tabs. 
8. **[Q8] Submission & deadline:** exact platform/link; **group number** (`Group[No]_Phase2.pdf`); **which Saturday** + timezone for "**Deadline: Saturday 12.00 PM**" (today is **Sat 28 Nov 2026**; Phase-2 PDF has no explicit date); public repo vs zip; optional recording/APK. 
9. **[Q9] State management:** confirm **Provider** (recommended) vs **Cubit** vs plain `setState`. 
10. **[Q10] Scope of "interactions":** confirm **in-memory** (non-persistent) effects only — no barcode scan, no live maps, no real signature capture, no real payments, no order-stock locking, no permission checks (Phase 2 no-backend + Figma board-08 future notes); **UI validation + SnackBar/dialog/state change** required. 

**Not blockers, but flag:** I could **not** read the PDFs or **view images** in this environment; text was extracted with `pdftotext`, Figma read via API (screen names/ids/tokens exact); **visual fidelity (exact in-screen layout/assets) must be verified against your Figma + `figcract` exports**; repo `bershama-mobile-pngs.zip` PNGs are **not** the Bershama screens and I couldn't view them. The `bershama-phase1-report.pdf` in this repo has no extractable text; `Mobile_APP-2.pdf` used instead. 
```
