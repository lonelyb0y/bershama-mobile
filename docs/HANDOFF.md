# Bershama Phase 2 — new-session handoff

> Read this first, then the files in §5. Everything below was verified on
> **2026-12-04** at commit `9e037f3` on `main`.

> This is the original baseline handoff. For the integrated app and current
> screen list, see the [project docs](README.md) and [screen map](screenshots/README.md).

## 1. What we are building

Flutter **UI-only** implementation of the 30 approved Figma screens for **Bershama**,
a pharmacy supply-chain app with four roles: Pharmacy Manager, Warehouse/Hub
Administrator, Logistics Dispatcher, Delivery Driver. University Phase 2 submission.

**Hard constraints**

- UI only: **no REST API, no `http`/`dio`, no Firebase, no database**. All data is
  mock Dart in `lib/data/mock/`.
- **Exactly the 30 Figma screens.** No extra language screen (flagged as a possible
  missing page, not added).
- Design system defined **once** (`ThemeData` + `AppColors` / `AppSpacing` /
  `AppRadius` / `AppTypography`). No hard-coded colors or font sizes in screens.
- Reusable widgets with parameters; dynamic lists (`ListView.builder` /
  `GridView.builder`); form validation; SnackBar/dialog/state feedback instead of
  API calls.
- Every screen reachable, back navigation works, bell → `/notifications`,
  Account → `/account`.
- `flutter analyze` **0 issues**, `flutter test` green, `flutter build apk --debug`
  succeeds.
- App name **Bershama**. Public repo: <https://github.com/lonelyb0y/bershama-mobile>.

## 2. Current state (verified)

| Check | Result |
|---|---|
| `dart format --set-exit-if-changed lib test` | clean |
| `flutter analyze` | **No issues found** |
| `flutter test` | **14/14 pass** |
| `flutter build apk --debug` | **Built app-debug.apk** |
| Git | `main` at `9e037f3`, working tree clean, pushed |

**Implemented for real (9 screens):** 01 splash, 02 sign in, 03 role selection,
04 notifications, 05 account & security, 06 pharmacy dashboard, 14 warehouse
dashboard, 20 dispatcher fleet control, 25 driver dashboard. Plus theme, 30 named
routes, models, mock repositories, Provider state, reusable widgets, real Figma
images, 30 design PNGs.

**Remaining (21 screens):** 07–13, 15–19, 21–24, 26–30. They have **no feature
file yet** — `AppRouter` falls back to a generic `ScreenStub` for their registered
route. Creating the file and registering the route is part of each task.

## 3. Source of truth for design

`docs/screenshots/design/NN-slug.png` — real 390×844 exports of every Figma screen.

**The `read` tool can open PNGs in this environment.** Open the screen's PNG and
copy its layout, copy, spacing and colors exactly. Do not guess from memory. Figma
file: `v807f91eFRfLMrX6VWxm4Y`, page `0:1` (link in the [docs index](README.md)).

Useful facts already extracted: root `#F4F7FB`; hero `#071329` (sign-in `#040B1A`);
ink `#14243D`; slate `#65758B`; primary `#2457A7`; cyan `#36A9E1`; hero subtitle
`#BED2EC`; hero date `#A6B6CF`; dark-blue feature card `#102B55`; success `#197363`;
warning `#956219`; divider `#DFE7F0`; 20 px inset; 16 px card radius; 68 px bottom nav.

## 4. Remaining screens

| # | Screen (Figma frame) | Create file under `lib/features/` | Route | Design PNG | Owner |
|---|---|---|---|---|---|
| 07 | Pharmacy · Medicine catalog | `pharmacy/medicine_catalog_screen.dart` | `/pharmacy/catalog` | `07-medicine-catalog.png` | Fatma |
| 08 | Pharmacy · Medicine detail | `pharmacy/medicine_detail_screen.dart` | `/pharmacy/medicine-detail` | `08-medicine-detail.png` | Fatma |
| 09 | Pharmacy · Cart | `pharmacy/cart_screen.dart` | `/pharmacy/cart` | `09-cart.png` | Menna |
| 10 | Pharmacy · Checkout | `pharmacy/checkout_screen.dart` | `/pharmacy/checkout` | `10-checkout.png` | Menna |
| 11 | Pharmacy · Order confirmation | `pharmacy/order_confirmation_screen.dart` | `/pharmacy/order-confirmation` | `11-order-confirmation.png` | Menna |
| 12 | Pharmacy · Order list | `pharmacy/order_list_screen.dart` | `/pharmacy/orders` | `12-order-list.png` | Menna |
| 13 | Pharmacy · Order & tracking | `pharmacy/order_tracking_screen.dart` | `/pharmacy/order-tracking` | `13-order-and-tracking.png` | Menna |
| 15 | Warehouse · Inventory | `warehouse/inventory_screen.dart` | `/warehouse/inventory` | `15-inventory.png` | Mohamed |
| 16 | Warehouse · Batch & FEFO | `warehouse/batch_fefo_screen.dart` | `/warehouse/batch-fefo` | `16-batch-and-fefo.png` | Mohamed |
| 17 | Warehouse · Incoming receiving | `warehouse/incoming_receiving_screen.dart` | `/warehouse/incoming-receiving` | `17-incoming-receiving.png` | Mohamed |
| 18 | Warehouse · Pick & pack | `warehouse/pick_pack_screen.dart` | `/warehouse/pick-pack` | `18-pick-and-pack.png` | Taha |
| 19 | Warehouse · Dispatch-ready | `warehouse/dispatch_ready_screen.dart` | `/warehouse/dispatch-ready` | `19-dispatch-ready.png` | Taha |
| 21 | Dispatcher · Assignment queue | `dispatcher/assignment_queue_screen.dart` | `/dispatcher/queue` | `21-assignment-queue.png` | Taha |
| 22 | Dispatcher · Shipment assignment | `dispatcher/shipment_assignment_screen.dart` | `/dispatcher/assignment` | `22-shipment-assignment.png` | Tasnim |
| 23 | Dispatcher · Route plan | `dispatcher/route_plan_screen.dart` | `/dispatcher/route-plan` | `23-route-plan.png` | Tasnim |
| 24 | Dispatcher · Shipment monitoring | `dispatcher/shipment_monitoring_screen.dart` | `/dispatcher/monitoring` | `24-shipment-monitoring.png` | Tasnim |
| 26 | Driver · Assigned route | `driver/assigned_route_screen.dart` | `/driver/route` | `26-assigned-route.png` | Tasnim |
| 27 | Driver · Current stop | `driver/current_stop_screen.dart` | `/driver/current-stop` | `27-current-stop.png` | Zeinab |
| 28 | Driver · Delivery details | `driver/delivery_details_screen.dart` | `/driver/delivery-details` | `28-delivery-details.png` | Zeinab |
| 29 | Driver · Proof of delivery | `driver/proof_of_delivery_screen.dart` | `/driver/proof-of-delivery` | `29-proof-of-delivery.png` | Zeinab |
| 30 | Driver · Completed receipt | `driver/completed_receipt_screen.dart` | `/driver/completed-receipt` | `30-completed-receipt.png` | Zeinab |

**Known polish gaps in the 9 "done" screens**

- 06 is missing Figma's `#102B55` feature card ("YOUR PHARMACY, CONNECTED / Supply
  with confidence. / Next delivery today · 12:15") and the "Quick replenishment"
  card; its light text currently sits on the light background. Compare 06/14/20/25
  to their PNGs and fix while working nearby.
- `docs/screenshots/README.md` still labels the 21 files "(stub)" — update as they land.
- Logo may change: replace `assets/images/bershama_logo.png`; `AppLogo` is the only path.

## 5. Files to read, in this order

1. `docs/screenshots/design/07-medicine-catalog.png` — one real screen, to see the
   fidelity level expected. Open it with `read`.
2. `lib/core/theme/app_colors.dart`, `app_spacing.dart`, `app_radius.dart`,
   `app_typography.dart` — tokens. Reuse, never invent colors/sizes.
3. `lib/core/widgets/figma_screen_scaffold.dart` — hero + body + `FigmaKpi` chrome
   used by every role screen. `app_bottom_nav.dart`, `app_card.dart`,
   `app_button.dart`, `status_chip.dart`, `empty_state.dart`, `app_loading.dart`,
   `app_error.dart` — reuse these before writing a new widget.
4. `lib/core/routes/app_routes.dart` + `app_router.dart` — 30 route constants and
   the switch to register new screens. `dashboardFor(role)` maps role → dashboard.
5. `lib/data/mock/` + `lib/data/repositories/` + `lib/models/` — shared mock data:
   order `#BS-261104-0842`, `EGP 4,050.00`, 45 packs, `SH-1104-27`, `CE-04`,
   `CAI-214`; medicines Panadol/Augmentin/Glucophage with exact prices and stock.
6. `lib/state/cart_notifier.dart` — seeded demo cart (45 packs, EGP 3,990 + EGP 60
   delivery = EGP 4,050). `session_notifier.dart` — user + light/dark.
7. `docs/screenshots/README.md` — full 30-screen → file → route → node-id table.
8. `docs/FIGMA_FIDELITY.md` — extracted geometry/colors/copy and honest limits.
9. `docs/plans/2026-11-28-bershama-phase2-flutter-ui.md` — the 45-task plan.
   **Written before the base:** T1–T11 are done; treat the rest as reference,
   especially **Appendix B (navigation edges)** and **Appendix C (team split)**.

## 6. Recipe for one screen

1. Open its design PNG with `read`; note hero text, cards, chips, buttons, footer.
2. Create `lib/features/<lane>/<screen>_screen.dart` as a `StatelessWidget` or
   `StatefulWidget`; compose `FigmaScreenScaffold` + existing widgets.
3. Pull data from the mock repositories/models; use `ListView.builder` /
   `GridView.builder` for lists; keep all copy/values verbatim from the PNG.
4. Wire every button: `Navigator.pushNamed(...)`, SnackBar, dialog, or in-memory
   state change. No dead buttons, no API calls.
5. Register the screen in `app_router.dart` (`case AppRoutes.x: return _page(...)`).
6. Add a smoke test under `test/features/...` (pump at 390×844 and 320×480, expect
   the screen title, no overflow) and a state/interaction test where it matters.
7. Run the verification in §8, then commit on a feature branch.

## 7. Navigation edges (acceptance tests)

- Common: 01→02; 02→03; 03→ role dashboard; bell (any) → 04; Account (any) → 05;
  05 sign out → 02; back returns to the previous role screen.
- Pharmacy: 06→07; 07→08; 08→09; 07→09; 09→10; 10→11; 11→13; 12→13; Orders tab→12.
- Warehouse: 14→15; 15→16; 14→17; 16→18; 18→19; **19→21**.
- Dispatcher: 20→21; 21→22; 22→23; 23→24.
- Driver: 25→27; 25→26; 27→28; 28→29; 29→30; 30→26.
- Cross-role: warehouse proof → order `#BS-261104-0842` shows Delivered in pharmacy
  history/tracking.

## 8. Verify before claiming done

```bash
# from the repo root
dart format lib test
flutter analyze          # must say: No issues found!
flutter test             # must be all green
flutter build apk --debug
```

Never report a screen complete without running these. Then commit and push.

## 9. Team split (8 active; Rana dropped)

| Member (ID) | Screens | Extra |
|---|---|---|
| Abdelrahman Hassanin Ahmed (241008983) | shared infra | theme, routes, assets, git/PR |
| Eman Mahmoud Mohamed (241009014) | 01–05 | models, mock, repositories, state |
| Fatma Ahmed El Sayed (241009202) | 06–08 | catalog, detail |
| Menna Mohamed Refaie (241008958) | 09–13 | cart, checkout, orders, tracking |
| Mohamed Sherif Mohamed (241009390) | 14–17 | inventory, FEFO, receiving |
| Taha Yasser Abdelrazek (241009362) | 18–21 | pick/pack, dispatch, queue |
| Tasnim Arafat Abobakr (241009305) | 22–26 | assignment, route, monitoring, today |
| Zeinab Hesham Mohamed (241008633) | 27–30 | polish + Part 1 docs + submission |

Every member needs their own branch, commits, a screenshot, clean analyze/test, and
must be able to explain their screens, structure, theme and navigation.

## 10. Still open

- **Q8:** submission platform/link, group number, which Saturday 12:00 + timezone.
- Final design-vs-app pixel check for all 30 screens (§1.3 pairs).
- Optional: update the team WhatsApp/poll messages — see
  `docs/plans/2026-11-28-bershama-phase2-whatsapp-ar.md` (written before the base;
  screens 01–06, 14, 20, 25 are now done).

## 11. Next move

Implement 07 first (it is the simplest full flow entry and unlocks 08/09), verify,
commit. Then proceed lane by lane in the order above. When the user says **"ابدأ"**,
use the subagent-driven approach on the remaining 21 screens.
