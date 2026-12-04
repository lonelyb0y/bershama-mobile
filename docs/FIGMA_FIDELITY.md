# Figma → Flutter fidelity notes

Source: Figma file `v807f91eFRfLMrX6VWxm4Y`, Page `0:1` (30 screens + 3 boards), and the corresponding SVG exports. The SVGs were parsed for fills and geometry; original embedded images were extracted into `assets/images/figma-export/`, and design PNGs were rendered into `docs/screenshots/design/`.

## Verified from SVG geometry (not guessed)

- Root screen: `<rect width="390" height="844" fill="#F4F7FB"/>` → **light background**.
- Status bar: 30 px navy (`#071329`; sign-in `#040B1A`).
- Dashboard hero: `<rect width="390" height="94" y=30 fill="#071329"/>` → **full-bleed dark hero, no rounded bottom**. Implemented by `FigmaScreenScaffold`.
- Card: `<rect x=20 y=140 width=350 height=118 rx=16 fill="#102B55"/>`; KPI cards at y=272 `rx=16 fill=white`; order card at y=425 `rx=16 fill=white` → **16 px radius cards** (`AppCard`, `FigmaKpi`).
- Figma fills actually used across screens (from SVG fill census): `#65758B` metadata, `#2457A7` primary, `#14243D` ink, `#071329` navy, `#EAF2FC` tint, `#36A9E1` cyan, `#BED2EC` hero subtitle, `#DFE7F0` divider, `#A6B6CF` date, `#102B55` dark-blue card, `#040B1A` deep hero, `#956219` priority, `#197363` verified, `#E9F5F0` success tint, `#FFF3DE` warning tint. All in `AppColors`.
- Embedded images (extracted, real Figma assets): start screen PNG; sign-in background JPEG; 3 catalog medicine photos; 1 detail photo; 3 cart photos; 3 design-system photos. **No logo was redrawn** — `AppLogo` uses the exported Figma logo (`assets/images/bershama_logo.png`) with `BoxFit.contain` (proportional crop).

## Reference copy and seed values from Figma

These are design references, not promises that the app starts in the same state or always shows the same values. For example, the shared order starts awaiting warehouse preparation; shipment and driver views change as it moves through the workflow.

- Sign in: "Welcome to BERSHAMA" / "Your supply chain, securely connected." / "Sign in" / "Explore the demo workspace" / "Populated training account. No real business or patient data." / "Remember me" / "Forgot password?" / "Encrypted access · Organization-managed accounts".
- Role selection: "Choose your workspace" / "One connected operation. Four focused roles." + 4 exact role subtitles + demo names; "Permissions follow your role".
- Dashboard 06: "Good morning, Mariam", "Al Shifa Pharmacy · Nasr City", "Next delivery today · 12:15", KPIs `03`/`EGP 28.4k`, "Arriving today", order `#BS-261104-0842` In transit, `Today, 09:15 · 3 items · 45 packs`, `EGP 4,050.00`.
- Warehouse 14: "El Obour operations", `18`/`07`, `6 priority orders`, `3 vehicles scheduled`, `126 orders`, `+12% vs prior week`, `Pick order #0842`.
- Dispatcher 20: "Cairo fleet control", `08 / 12`, `07`, `4 available at hub`, `2 priority shipments`, `8 active routes`, schematic labels `El Obour hub / Heliopolis / Nasr City`, `CAIRO · SCHEMATIC / NOT FOR NAVIGATION`.
- Driver 25: "Let's deliver, Ahmed", "Cairo East · CAI-214 · Shift ends 17:00", "Next stop: Al Shifa", `1 / 3`, `EGP 2,180`, `18 Abbas El Akkad St, Nasr City`, `#0842 / SH-1104-27`.
- Notifications 04: exact 5 items incl. "Your order is on its way", `11:20 · Order update`, "Mark all as read", filter chips `All (5) / Orders / Stock / System`.
- Account 05: "Verified account", "Demo profile", "Last changed 21 Oct 2026", "Two-step verification / Enabled", "Language / English · Egypt (EGP)".
- Cart 09/10 seeded: 20×Panadol EGP 840 + 10×Augmentin EGP 2,250 + 15×Glucophage EGP 900 = 45 packs, EGP 3,990 + EGP 60 delivery = **EGP 4,050**.
- Catalog/detail: "Panadol Advance", "500 mg · 24 tablets", "1,280 available", `EGP 42.00`, FEFO batch `PND-2608`, `31 Aug 2028`, bin `A-03-02`, available/reserved `1,280 / 240`, storage `15–25°C · Dry place`.

## Integrated screens and behavior

- All 30 approved named screens are implemented. Pharmacy 07–13, warehouse 15–19, and driver 26–30 were adapted from team submissions; dispatcher 21–24 was built from the design PNGs. See the [screen map](screenshots/README.md) for workflow coverage.
- The exported splash, logo, and medicine photos are bundled. The shared scaffold keeps the Figma-style dark hero and light-mode background, uses a dark body in dark mode, and compacts or hides the hero and footer as needed while the keyboard is open.
- Checkout, packing, assignment, route release, and proof update one in-memory order. The original `12:00–14:00` demo slot has sample route timing; other slots show the chosen window without a predicted arrival or traffic assessment.
- Capacity is a demo constraint, not a vehicle spec: CAI-214 has room for 44 more cartons and 440 kg (60 cartons and 500 kg total, with 16 cartons and 60 kg on board). CAI-306 has the design's 320 kg free payload and a demo-only cap of 60 additional cartons; its total capacity and existing load are not specified. Carton counts and weight use seed-based estimates, not product dimensions.

## Verification and limits

- Widget tests exercise the named routes at 390×844 and 320×480, focused search and proof fields with simulated keyboard insets, and the shared order across all four roles. These are not pixel comparisons or real-device checks. Compare `docs/screenshots/design/*.png` against the running app to assess exact visual fidelity.
- The maps, route distances, temperatures, scans, and signatures are offline samples. There is no live navigation, traffic, telemetry, authentication, or persistence.
- Figma board 08 has no prototype links ("NO INTERACTIONS ATTACHED"); navigation follows the [written handoff](HANDOFF.md).
