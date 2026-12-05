# Bershama Team Integration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Integrate the teammates' existing submissions, build the missing dispatcher screens, and verify all 30 screens in one Flutter project before publishing the integration branch.

**Architecture:** Keep the canonical app entrypoint, router, shared theme and offline state. Compare each submitted screen with the matching Figma export, adapt it in its existing lane, and serialize edits to the shared router, state and manifest.

**Tech Stack:** Flutter, Dart, Provider, Git.

**Spec:** [Handoff](../HANDOFF.md), [screen and route map](../screenshots/README.md), [Figma](https://www.figma.com/design/v807f91eFRfLMrX6VWxm4Y/Untitled?node-id=0-1), and the team archives shared separately.

## Global Constraints

- Implement the 30 approved Figma screens. Reuse the existing Account & Security and Notifications pages wherever the UI calls for them. Do not create duplicate accounts, new roles, or unrelated features.
- UI only: no REST API, `http`/`dio`, Firebase, or database. Use shared Dart mocks, theme tokens, and reusable widgets.
- Branch from the existing history as `integration/team-screens`; do not rewrite or push to `main`. Preserve original commit messages and authors when commits or patches supply them. For new commits, use plain English or Egyptian Arabic, e.g. `Connect the pharmacy screens` or `ربط شاشات الصيدلية`. For plain files, only credit verified contributors; never guess Git identities, forge commits, or add contact details from the poll.
- Keep project documentation under `docs/`, with a [docs index](../README.md), plans in `docs/plans/`, and the root `README.md` as a pointer. Leave platform template files in place.
- Treat inputs as evidence: exclude nested projects, generated caches, APKs, secrets, and unneeded dependencies from the public repo.

## Review Focus

- Missing or duplicate submissions: record each screen's source and flag conflicts instead of replacing good code silently.
- Missing assets: verify referenced assets are bundled and load, particularly when an image widget has a fallback.
- Broken deep links and back navigation: test missing and unknown IDs, dashboard-to-detail edges, shared bell/account actions, and back.
- Cross-role state: prove that driver proof updates the same order shown in pharmacy history and tracking. If one of those flows is missing, mark the check unverified and do not claim all 30 screens are complete.
- Layout regressions: check visible screens at the 390×844 design size and at 320×480 for overflow.

### Task 1: Inventory submissions and establish provenance

**Files:** Read the Drive exports and `bershama (2).zip`; match against `docs/HANDOFF.md` and `docs/screenshots/README.md`. No app edits.

- [x] Locate the ZIP and compare it with the clean `01a079c` checkout. It contains a standalone prototype overlapping 01–03 and 06, not any of the 21 pending screens and not Git history. Use it as reference only.
- [x] Verify the shared folder can be listed without the Drive connector. It shows three ZIPs; the listing alone does not verify their code or contributors.
- [x] Obtain the three ZIPs from the shared folder without changing Drive permissions. The larger prototype has the same five app Dart files as the local ZIP, with only the sign-in source changed. It still does not replace a role submission.
- [x] Map the files to roles, Figma screens, and routes. The archives contain no individual Git attribution, and the role poll is not proof of authorship. The integration excludes unverified individual credit, poll details, and archive links.
- [x] Report missing submissions or duplicate versions. The user approved building missing screens; record these as new integration work, not as teammate submissions.

**Source coverage:** Pharmacy 07–13, warehouse 15–19, and driver 26–30 are present as source in standalone apps; 06, 14 and 25 overlap with existing dashboards. The previewed source is not yet wired into the canonical app. No submitted dispatcher screens 21–24 were found, and the ZIPs do not establish individual authorship.

### Task 2: Connect the shared app and demo order

**Files:** `lib/app.dart`, `lib/core/routes/`, `lib/core/widgets/`, `lib/state/`, `lib/data/`, `lib/models/`, `pubspec.yaml`, and focused tests. Preserve the existing screen and asset structure.

- [x] Test and connect the shared lifecycle for order `#BS-261104-0842`: checkout → warehouse prep → dispatcher release → driver proof → pharmacy tracking. Keep one source of truth across roles and keep sample actions in memory.
- [x] Verify the existing Account & Security, notification, startup, and role dashboard links; test back behavior and asset-bundle loading. Use existing common widgets, route names, theme and repositories.

### Task 3: Pharmacy and warehouse submissions

**Files:** `lib/features/pharmacy/`, `lib/features/warehouse/`, and lane tests. Shared route registration happens in `lib/core/routes/app_router.dart` after the lane code is available.

- [x] Test the real screen and next navigation edge before each lane import. Adapt pharmacy 07–13 from `browse.dart`, `checkout.dart`, and `orders.dart`; adapt warehouse 15–19 from `overview.dart` and `operations.dart`. Keep the canonical dashboards at 06 and 14.
- [x] Connect the pharmacy and warehouse controls to the shared cart and order, including 19 → 21. Do not import a second app entrypoint, a separate theme, or the APK. Review and commit each lane in plain language.

### Task 4: Build the four missing dispatcher pages

**Files:** `lib/features/dispatcher/{assignment_queue,shipment_assignment,route_plan,shipment_monitoring}_screen.dart`, dispatcher route registrations and tests.

- [x] Write route and flow tests for 20 → 21 → 22 → 23 → 24. Verify queue search and tabs, assignment confirmation, route release, and monitoring status.
- [x] Implement 21–24 from the four PNGs and shared demo data. Keep the schematic route and temperature telemetry offline; match `SH-1104-27`, route `CE-04`, and vehicle `CAI-214`. Connect the warehouse handoff, Account and Notifications. Review and commit these as newly built screens.

### Task 5: Driver submission

**Files:** `lib/features/driver/`, driver route registrations and tests.

- [x] Test 25 → 26 and 25 → 27 → 28 → 29 → 30 → 26, including incomplete and successful proof. Adapt the five submitted classes from the driver Dart source, keep the canonical dashboard 25, and replace its standalone app, routes and account shell with shared ones.
- [x] Confirm successful proof updates pharmacy tracking for the same order. Review and commit the lane.

### Task 6: Verify and publish the unified project

**Files:** Integration tests under `test/`; `docs/screenshots/README.md` for accurate status.

- [x] Test common navigation and the handoff's lane edges for all 30 screens. Test form feedback, asset loads, both phone sizes, and cross-role order state in one app.
- [x] Run `git diff --check`, `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, `flutter test`, and `flutter build apk --debug`. The debug APK built and 81 tests passed; no device run or pixel comparison was performed.
- [ ] Before publishing, report all covered screens and any residual gaps; do not claim incomplete checks passed. Credit verified contributors only and note uncertain attribution rather than inventing it. Keep the user's raw archives out of the repository.
- [ ] Push `integration/team-screens` to `lonelyb0y/bershama-mobile` without rewriting history or updating `main`. Verify the remote SHA and report the branch, actual checks, and remaining gaps before starting new features.
