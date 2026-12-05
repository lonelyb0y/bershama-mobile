# Bershama

**Bershama** — Pharmaceutical Logistics & Distribution mobile app. Flutter Phase 2 UI implementation of the Phase 1 Bershama design.

- **Phase 2 submission:** [pinned UI-only source](https://github.com/lonelyb0y/bershama-mobile/tree/3d7cf08ef8251de606957e8b4169c0a37f4d5ba8). It has no API, backend, or database.
- **Feature build:** The core demo still runs with mock data; its optional online helper is not part of the Phase 2 submission.
- **Design source:** Figma `https://www.figma.com/design/v807f91eFRfLMrX6VWxm4Y/Untitled?node-id=0-1` — **30 mobile screens + 3 supporting boards**, Android 390×844.
- **Design system:** Inter throughout; palette `#071329 / #102B55 / #2457A7 / #2878D0 / #36A9E1 / #FFFFFF / #F4F7FB`; type scale 32/24/22/16/14/12/10; spacing 4·8·12·16·20·24·32; radius 8·12·16·20; 20px inset · 14px gap · 48px actions · 44px search · 68px nav; status includes text, never color alone; **light + dark**.
- **Roles:** Pharmacy Manager · Warehouse/Hub Administrator · Logistics Dispatcher · Delivery Driver.
- **Order status:** `Submitted → Prepared → Dispatched → Delivered or Problem Reported`; shared order `#BS-261104-0842`, `EGP 4,050`, `45 packs / 3 cartons / 8.4 kg`, `SH-1104-27`, `CE-04`, `CAI-214`, COD, Cairo UTC+2.

## Docs

- [Handoff](HANDOFF.md) — baseline, screen owners as originally planned, and navigation.
- [Team integration plan](plans/2026-12-04-bershama-team-integration.md) — how submissions are checked, merged, credited and published.
- [Phase 2 plan](plans/2026-11-28-bershama-phase2-flutter-ui.md) and [team messages in Egyptian Arabic](plans/2026-11-28-bershama-phase2-whatsapp-ar.md) — original plan and draft messages.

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

- [Design exports](screenshots/design/) (30 PNGs) and the [screen map](screenshots/README.md).
- Images extracted from the SVG export: [`assets/images/figma-export/`](../assets/images/figma-export/) and the [Bershama logo](../assets/images/bershama_logo.png).
- [Figma layout, colors, and copy](FIGMA_FIDELITY.md).

## Demo upgrades

- **Open demo accounts** on the splash opens any of the four role dashboards without a password. Use **Account → Switch demo workspace** to change roles without resetting the demo order. **Continue** keeps manual sign-in available.
- Use the **Language** menu on the splash or in Account for English or Arabic. Arabic uses a right-to-left layout. Product names, shipment IDs, and some demo metadata retain their source labels.
- From **Warehouse → Inventory**, choose **View in 3D** on a product. Drag the carton or use the rotate and reset buttons. It is a sample carton, not a scan or a packing specification.
- Open **Help** from a signed-in dashboard. The bundled English/Arabic knowledge base works without a connection. Search by stock item or SKU, or ask where a page is. Only your explicit tap on a local suggestion can open a screen.

### Optional online AI

The default APK works offline and has no relay configured. To enable real AI,
run the relay with `node server/relay.mjs` and provide `OPENAI_API_KEY`,
`OPENAI_MODEL`, and a separate random `BERSHAMA_RELAY_TOKEN` of at least 32
characters through the server environment. Use a model your provider account
supports. The relay listens on loopback port 8787. Keep it behind a private
HTTPS reverse proxy with connection, request and body limits; do not expose
the raw port or log request bodies or authorization headers. Rotate the relay
token when access changes.

Point a development build at that relay, for example:

```bash
flutter build apk --debug \
  --dart-define=BERSHAMA_AI_ENDPOINT=https://relay.example/v1/assistant
```

In Help, turn on online help explicitly and enter the relay token, **not**
the upstream provider key. The build has no upstream key. Online mode sends
the question and language to the configured service; free-text questions can
contain sensitive details, so don't enter personal, patient, or account data.
Check your provider's retention settings. The offline helper remains
available if the relay fails. The app does not execute actions from model text.

## Integrated app

The app has all 30 approved screens. The pharmacy (07–13), warehouse (15–19),
and driver (26–30) screens were adapted from team submissions. The dispatcher
screens (21–24) were built from the approved Figma designs. All roles use the
same Account & Security and Notifications pages.

To try the demo, place an order as Pharmacy Manager, sign out, then use the
Warehouse, Dispatcher, and Driver roles in order to pack, assign, and deliver
it. Sign back in as Pharmacy Manager to see the delivery in order history and
tracking. All data is in memory and resets when the app restarts.

The map, barcode scans, signature, and temperature readings are demos, not
live integrations. The dispatcher queue contains one actionable shipment.

The [integration tests](../test/features/integration/) open every route at
390×844 and 320×480, and follow an order across all four roles. These are
widget tests, not pixel comparisons with the design PNGs.

## Team

See the [original team split](HANDOFF.md#9-team-split-8-active-rana-dropped).
The submissions supplied role-level source, not individual Git history. They
are credited by role rather than assigning unverified authorship.

## Submission (Phase 2)

`Group[No]_Phase2.pdf` + public repo link or zip; `flutter clean`; no `build/`. Optional 1–3 min recording / APK.
