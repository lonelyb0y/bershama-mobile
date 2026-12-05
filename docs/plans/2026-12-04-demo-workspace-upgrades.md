# Demo Workspace Upgrades Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship a verified Android APK with ready-to-use demo profiles, a 3D inventory preview, two helper modes, and accessible English/Arabic UI.

**Architecture:** Reuse the four demo profiles, role chooser, and named routes. Put the inventory preview and helper in overlays rather than replacing existing screens. The offline helper searches bundled knowledge and inventory; the real AI mode sends opted-in questions to a configured relay. Only the app’s role-scoped suggestions can navigate.

**Tech Stack:** Flutter, Dart, Provider, bundled artwork.

**Spec:** This plan extends the [integrated demo](../README.md) and its Android APK. Roles open without credentials, inventory items have a rotating mock carton, the helper works offline or with a real model, and the UI supports English, Arabic and assistive technology.

## Global Constraints

- Keep the existing 30 routes, manual sign-in option, role dashboards, session theme and one shared demo order. The core demo remains offline; only opted-in AI questions use the configured server. No upstream AI credentials in the app or source.
- Use the existing four profiles; do not create separate copies of the cart or order or add passwords to the demo profiles. First launch asks for a role rather than guessing one.
- Use bundled product artwork where available. Mark the 3D carton as a demo preview, not an exact product scan. Keep stock and batch information accessible without the preview.
- The helper is read-only. It may suggest app destinations for the active role and products from the local repository; it does not perform business actions, give medical advice, or route from user input directly.
- Support English and Arabic (`ar`), RTL/LTR, large text, clear labels and touch targets, keyboard interaction and no mandatory gestures. Keep product trademarks, SKUs and demo IDs intact.
- Publish the tested feature release as `featerus`, based on `integration/team-screens`. Keep docs in `docs/` and use plain-language commit messages. The Phase 2 report targets the separate pinned UI-only revision, not the AI-enabled release.

## Review Focus

- Entering a different demo workspace must change Account’s profile without resetting the shared order.
- The manual sign-in and sign-out paths must remain separate from one-tap demo entry.
- A product without artwork must still get a usable 3D carton and visible details.
- The 3D preview and helper must be usable at 320×480 with keyboard or touch controls as appropriate.
- An unsupported question or page from another role must not cause an action or bypass the role’s navigation.

### Task 1: Ready-to-use demo accounts

**Files:** `lib/features/common/{splash_screen,role_selection_screen,account_security_screen}.dart`, `test/features/shared/` and affected startup tests.

**Interfaces:** Use the existing `mockUsers`, `SessionNotifier.signIn(AppUser)` and `AppRouter.dashboardFor(Role)`; no new route or storage API.

- [ ] Add widget tests: a demo shortcut from the splash opens the four account choices without entering credentials; each profile opens the correct dashboard and appears in Account. From Account, switch workspaces and verify the shared repository instance and order are unchanged. Verify the manual sign-in and sign-out routes still work.
- [ ] Run the tests and confirm the demo shortcut and workspace switching are absent.
- [ ] Keep the manual route on the existing `Continue` action. Add `Open demo accounts` on the splash and `Switch demo workspace` on Account. Use the existing account chooser; selecting a profile replaces the workspace stack and sets its session user.
- [ ] Run the tests and commit as `Make demo accounts one tap away`.

### Task 2: Rotating inventory cartons

**Files:** `lib/features/warehouse/{inventory_screen,inventory_item_preview}.dart`, `test/features/warehouse/inventory_item_preview_test.dart`.

**Interfaces:** `Future<void> showInventoryItemPreview(BuildContext context, Medicine medicine)` opens an overlay with the selected product; it does not mutate inventory.

- [ ] Test `View in 3D` on a real inventory row. The preview names the same product and SKU, rotates on drag, supports labeled rotate and reset controls, and closes back to the same inventory search. Test a narrow device and an item with no artwork.
- [ ] Run the tests and confirm the preview does not exist.
- [ ] Render a simple perspective carton from multiple faces, using theme colors and the product’s bundled image or a plain label. Show stock and SKU as ordinary accessible text. Do not load models or renderers from the network.
- [ ] Run the tests and commit as `Add a 3D inventory preview`.

### Task 3: Inventory and navigation helper

**Files:** `lib/features/assistant/{demo_helper,demo_helper_sheet}.dart`, `lib/core/widgets/figma_screen_scaffold.dart`, `test/features/assistant/`.

**Interfaces:** `DemoHelper.reply(String query, Role role)` returns a reply with message text and typed, allowlisted suggestions. `showDemoHelper(BuildContext context)` opens a chat overlay for the active profile; routes are opened only by an explicit suggestion tap using existing route constants and argument helpers.

- [ ] Test names and SKUs inside natural questions, no results, empty input, and role-scoped navigation. Verify no repo mutation on submission, and that tapping a suggestion opens the matching real screen; cover keyboard inset at 320×480.
- [ ] Run the tests and confirm there is no helper entry or reply yet.
- [ ] Add a `Help` action on authenticated workspace dashboards. Use the local medicine repository for results and a small role-to-destination table for navigation: pharmacy catalog/orders, warehouse inventory/batches, dispatcher queue/routes, driver route/current stop, plus shared Account and Notifications.
- [ ] Return honest fallback help for unsupported questions. Do not present inventory results as drug recommendations or claim to predict live stock or delivery.
- [ ] Run the tests and commit as `Add an offline stock and navigation helper`.

### Task 4: Real AI helper

**Files:** `lib/features/assistant/`, Android network permission, `server/`, and client and relay tests.

- [ ] Test the HTTPS relay client’s explicit online opt-in, timeouts and invalid response fallback, and verify that model output stays plain text. Test server authorization and a fake provider response without external calls.
- [ ] Add an optional online mode with private relay access (no bundled credential), document where a deployer configures the real model and provides a relay URL. Send only the question and locale, never account or order data. Keep local suggestions typed and role-restricted in both modes.

### Task 5: Localization and accessibility

**Files:** `lib/l10n/`, app and session, shared chrome, each role’s screens, and widget tests.

- [ ] Test switching between English and Arabic, preserving role and repository state, navigating RTL, and operating key flows with large text and discoverable labels.
- [ ] Use app-owned Arabic strings and Flutter’s locale delegates for built-in controls. Localize screen titles, navigation, labels, dialogs and the helper/preview; keep directional layouts and readable contrast.
- [ ] Verify the new sheets with keyboard/screen-reader semantics, 320×480, RTL and larger text. Document real-device validation that could not be performed.

### Task 6: Verify and build the APK

**Files:** `docs/README.md` and focused or integration tests as needed.

- [ ] Exercise profile switch → warehouse item preview → helper search → suggested batch details. Rerun the existing cross-role journey and route tests.
- [ ] Run `git diff --check`, Dart formatting, `flutter analyze`, `flutter test`, relay tests, and `flutter build apk --debug`. Verify the built artifact and give its path. Report real-provider and device checks separately from stub and widget tests and put feature usage in the docs index.
