# Bershama

**Bershama** — Pharmaceutical Logistics & Distribution mobile app. Flutter Phase 2 UI implementation of the Phase 1 Bershama design.

- **UI only. No APIs / no backend / no database.** All data is mock (dummy) data in Dart.
- **Design source:** Figma `https://www.figma.com/design/v807f91eFRfLMrX6VWxm4Y/Untitled?node-id=0-1` — **30 mobile screens + 3 supporting boards**, Android 390×844.
- **Design system:** Inter throughout; palette `#071329 / #102B55 / #2457A7 / #2878D0 / #36A9E1 / #FFFFFF / #F4F7FB`; type scale 32/24/22/16/14/12/10; spacing 4·8·12·16·20·24·32; radius 8·12·16·20; 20px inset · 14px gap · 48px actions · 44px search · 68px nav; status includes text, never color alone; **light + dark**.
- **Roles:** Pharmacy Manager · Warehouse/Hub Administrator · Logistics Dispatcher · Delivery Driver.
- **Order status:** `Submitted → Prepared → Dispatched → Delivered or Problem Reported`; shared order `#BS-261104-0842`, `EGP 4,050`, `45 packs / 3 cartons / 8.4 kg`, `SH-1104-27`, `CE-04`, `CAI-214`, COD, Cairo UTC+2.

> **New to the project?** Read [`docs/HANDOFF.md`](docs/HANDOFF.md) first — verified
> state, the 21 remaining screens, the file map and the per-screen recipe.

## Project structure (`lib/`)

```
lib/
  main.dart            # entrypoint
  app.dart             # MaterialApp + Provider + theme + routes
  core/
    theme/             # app_colors, app_typography, app_spacing, app_radius, app_shadows, app_theme (2.3)
    routes/            # app_routes (30 routes), app_router (2.2)
    constants/         # app_constants
    widgets/           # reusable widgets (2.4) + empty/loading/error (B.3)
  models/              # Dart models (2.5)
  data/
    mock/              # static dummy lists (no DB/API)
    repositories/      # data/repository layer serving mock data (B.4)
  state/               # Provider ChangeNotifiers (session, cart) (B.4)
  features/
    common/            # 01-05
    pharmacy/          # 06-13
    warehouse/         # 14-19
    dispatcher/        # 20-24
    driver/            # 25-30
test/                  # flutter_test
```

## How to run

```bash
flutter pub get
flutter run                 # emulator or device
flutter analyze             # zero issues
flutter test                # all green
flutter build apk --debug   # or `flutter build appbundle`
```

## Figma assets & fidelity

- Real screen exports: `docs/screenshots/design/` (30 PNGs) + mapping table in `docs/screenshots/README.md` (design vs app for §1.3).
- Real images extracted from your SVG export: `assets/images/figma-export/` (start screen, sign-in background, medicine/cart/design-system photos) + `assets/images/bershama_logo.png` (do not redraw; proportional crop).
- Exact Figma geometry/colors/copy and the honest limits: `docs/FIGMA_FIDELITY.md`.

## Base status

Scaffolding + design system + routing + reusable widgets + models + mock repository + Provider + light/dark + splash→sign-in→role→dashboard + shared screens are implemented and verified (`flutter analyze` clean, `flutter test` green, `flutter build apk` succeeds). Screens **01–05** + role dashboards are real; **screens 06–30** are registered routes with titled stubs for the team to implement per the plan's **1.3 screen mapping** (every route name + Figma node id + intended navigation in the team plan). No hard-coded colors/font sizes; no backend; no APIs.

## Team

8 members (Phase 1 list minus Rana); see the team plan **§1.4 Team Task Distribution** and per-member split. Every member must have own commits (feature branch + PR) and be ready for individual discussion.

## Submission (Phase 2)

`Group[No]_Phase2.pdf` + public repo link or zip; `flutter clean`; no `build/`. Optional 1–3 min recording / APK.
