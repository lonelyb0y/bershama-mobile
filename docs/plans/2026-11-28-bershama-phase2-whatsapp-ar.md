# Bershama Phase 2 — رسايل واتساب + تصويت (Egyptian Arabic / مصري، بسيط، من غير تعقيدات)

الخطة الكاملة (بالإنجليزي، 45 task): `docs/superpowers/plans/2026-11-28-bershama-phase2-flutter-ui.md`
التنفيذ: **subagents** (subagent-driven) لما الفريق يرد وتقول "ابدأ". 
قواعد عامة لكل حد: Flutter **UI بس**، **مفيش API/backend/database**، البيانات **mock في Dart**، **مفيش hard-coded colors/font sizes**، `flutter analyze` **صفر errors** + `flutter test` **كله أخضر**، branch + PR، commit بتاعك، screenshot لكل شاشة. 
**Done =** analyze نظيف + tests نجحت + الشاشة زي Figma + screenshot + PR.

---

## 📩 رسالة افتتاحية للفريق

السلام عليكم جماعة 👋
مشروع **Bershama** Phase 2 — تحويل كل شاشات Figma لـ **Flutter app** (UI بس، مفيش backend، البيانات mock). 
كل واحد عنده **tasks جاهزة ومحددة** في الرسايل دي، من غير أي غموض. 
هبعت لكل واحد رسالة + **poll تصويت**. ردوا على الـ poll عشان نتأكد. 
لو حد مش هيعرف تاسك، أي حد يقول ونعيد التوزيع. بعد ما تأكدوا هبدأ بالـ **subagents**. 
ملاحظة: الفريق ناقص واحد (**Rana** مسحت)، فبنشتغل بـ **8**. 
القائمة الكاملة في الرسايل. بالتوفيق 🚀

---

## 👤 1) Abdelrahman Hassanin Ahmed · 241008983

السلام عليكم Abdelrahman 👋
تاسكاتك (**البنية الأساسية** — من غيرها الكل واقف):

• **T1** — إنشاء مشروع Flutter `bershama_mobile` في **repo منفصل** + `.gitignore` (يتجاهل `build/`, `.dart_tool`) + `analysis_options` + README + `flutter analyze` نظيف.
• **T2** — نظام التصميم في الكود: `app_colors.dart` (#071329,#102B55,#2457A7,#2878D0,#36A9E1,#FFFFFF,#F4F7FB + status), `app_typography.dart` (Inter: 32/24/22/16/14/12/10), `app_spacing.dart` (4/8/12/16/20/24/32 + inset20/gap14/action48/search44/nav68), `app_radius` (8/12/16/20), `app_theme.dart` **light + dark ThemeData**. مفيش colors/sizes في الشاشات.
• **T3** — الـ Routing: `app_routes.dart` + `app_router.dart`, **30 route** (الأسماء في الخطة), **bottom nav 4 أزرار لكل role**, **bell → /notifications**, **Account → /account**, back navigation, args. **كل edges في Appendix B = tests.**
• **T8** — الـ Assets: تسجيل الصور/الأيقونات/الخطوط في `pubspec.yaml`, **splash**, **custom app icon** (مش اللي في Flutter الافتراضي), **Inter TTFs**.

**Screens:** مفيش شاشة ليك، أنت بتجهّز الـ scaffolding + الـ theme + الـ routes اللي باقي الفريق بيبني عليها. 
**Deliverable:** المشروع بيـ run + analyze نظيف + nav test + PR.

📊 **Poll (WhatsApp):** "Abdelrahman، تاسكاتك T1,T2,T3,T8 (scaffolding/theme/routes/assets) مظبوطة؟"
- تمام، هاخدها ✅
- عايز أعيد التوزيع 🔄
- مش هقدر أخدها 🙏

---

## 👤 2) Eman Mahmoud Mohamed · 241009014

السلام عليكم Eman 👋
تاسكاتك (**الـ shared + Common**):

• **T4** — **Dart models**: `Medicine`, `Batch`, `CartItem`, `OrderItem`, `Order`, `OrderStatus`, `Shipment`, `DeliveryStop`, `ProofOfDelivery`, `Driver`, `Vehicle`, `RoutePlan`, `AppNotification`, `AppUser`, `Role`, `Address`, `DeliverySlot`, `StockAdjustment`, `ReceivingLine`, `PickLine` (+const +copyWith +==/hashCode).
• **T5** — **mock data + repository layer** (`data/mock`, `data/repositories`, async API, **مفيش http/Firebase/sqflite**), نفس الـ order `#BS-261104-0842` مشترك بين الـ roles, `EGP 4,050`, manifest `45 packs/3 cartons/8.4 kg`, `SH-1104-27`, `CAI-214`, `CE-04`, demo users, `Panadol Advance 500 mg PND-500-24 bin A-03-02 1,280/240 packs EGP 42.00 expiry 31 Aug 2028`, Cairo UTC+2. 
• **T6** — **State**: `Provider` `SessionNotifier`, `CartNotifier`, `OrdersNotifier`, theme mode; `setState` بس للـ local.
• **T9** — **01 Splash** `/splash` → **02 Sign in** `/sign-in` (form validation email + password≥6, **demo mode + roles**, `Sign in securely`, Demo shortcut) → **03 Role selection** `/role-selection` (4 roles → dashboards, demo accounts). 
• **T10** — **04 Notifications** `/notifications` (list dynamic, empty, read, **من الـ bell في أي role**).
• **T11** — **05 Account & security** `/account` (profile, **theme toggle**, **Sign out → /sign-in**, Account tab).

**Screens:** 01, 02, 03, 04, 05. 
**Deliverable:** models + mocks + repos + state + 5 شاشات + tests + PR.

📊 **Poll (WhatsApp):** "Eman، تاسكاتك T4,T5,T6 + T9,T10,T11 (01–05 + models + mock + state) مظبوطة؟"
- تمام، هاخدها ✅
- عايز أعيد التوزيع 🔄
- مش هقدر أخدها 🙏

---

## 👤 3) Fatma Ahmed El Sayed · 241009202

السلام عليكم Fatma 👋
تاسكاتك (**Pharmacy lane**، قبلها لازم T1–T7 جاهزين):

• **T12** — **06 Pharmacy dashboard** `/pharmacy/dashboard` (KPIs, `Explore medicine catalog`→07, nav, states).
• **T13** — **07 Medicine catalog** `/pharmacy/catalog` (search + in-memory filter + chips, dynamic `ListView.builder`/`GridView`, `Select medicine`→08, `View cart · 45 packs`→09, **Hero**→08, empty/no-match/loading/error).
• **T14** — **08 Medicine detail** `/pharmacy/medicine-detail` (dosage, FEFO/batch, availability, EGP, `Add N packs · EGP X`→09, `QuantityStepper`, **Hero**, back→07).

**Screens:** 06, 07, 08. 
**Deliverable:** 3 شاشات زي Figma + tests + PR.

📊 **Poll (WhatsApp):** "Fatma، تاسكاتك T12,T13,T14 (06–08 Pharmacy) مظبوطة؟"
- تمام، هاخدها ✅
- عايز أعيد التوزيع 🔄
- مش هقدر أخدها 🙏

---

## 👤 4) Menna Mohamed Refaie · 241008958

السلام عليكم Menna 👋
تاسكاتك (**Pharmacy order flow**):

• **T15** — **09 Cart** `/pharmacy/cart` (dynamic list, edit qty min1, remove, totals `EGP 4,050.00`, empty, `Continue to checkout`→10, SnackBar, double-tap safe).
• **T16** — **10 Checkout** `/pharmacy/checkout` (**form + validation** address/recipient/slot/COD `Cash on delivery`, `Place order · EGP 4,050`→11 **مرة واحدة**, `OrdersNotifier.placeOrder`).
• **T17** — **11 Order confirmation** `/pharmacy/order-confirmation` (`#BS-261104-0842` created, `View order details`→13 **مش 12**, manifest, COD `EGP 4,050`).
• **T18** — **12 Order list** `/pharmacy/orders` (dynamic, filters by status, `Track delivery`→13, `OrderCard`, empty/loading/error, Orders tab).
• **T19** — **13 Order & tracking** `/pharmacy/order-tracking` (`Submitted→Prepared→Dispatched→Delivered|Problem Reported`, courier, ETA `12:15`, milestones, Delivered `04 Nov 12:08`, نفس الـ `OrderRepository`).

**Screens:** 09, 10, 11, 12, 13. 
**Deliverable:** 5 شاشات + tests + PR.

📊 **Poll (WhatsApp):** "Menna، تاسكاتك T15,T16,T17,T18,T19 (09–13 Pharmacy) مظبوطة؟"
- تمام، هاخدها ✅
- عايز أعيد التوزيع 🔄
- مش هقدر أخدها 🙏

---

## 👤 5) Mohamed Sherif Mohamed · 241009390

السلام عليكم Mohamed 👋
تاسكاتك (**Warehouse lane**، قبلها لازم T1–T7 جاهزين):

• **T20** — **14 Operational dashboard** `/warehouse/dashboard` (KPIs `Orders to pick 18`, `6 priority orders`, `Cargo temperature 21.4°C within 15–25°C`, `Inventory nav→15`, `Receive IN-261104-18`→17, states).
• **T21** — **15 Inventory** `/warehouse/inventory` (search medicine/SKU/batch/expiry in-memory, available vs reserved `1,280/240 packs` exclude reserved, `Select batch record`→16, stacked rows, states).
• **T22** — **16 Batch & FEFO** `/warehouse/batch-fefo` (batches, earliest expiry `31 Aug 2028`, **FEFO expiry priority**, `Allocate FEFO batch`→18, `Confirm available quantities`, stock adjustment + prep status **in-memory**, SnackBar).
• **T23** — **17 Incoming receiving** `/warehouse/incoming-receiving` (replenishment، **مش مطلوبة لكل order**, PO `IN-261104-18` `900 packs`, receiving lines, **form + validation** received vs ordered, states).

**Screens:** 14, 15, 16, 17. 
**Deliverable:** 4 شاشات + tests + PR.

📊 **Poll (WhatsApp):** "Mohamed، تاسكاتك T20,T21,T22,T23 (14–17 Warehouse) مظبوطة؟"
- تمام، هاخدها ✅
- عايز أعيد التوزيع 🔄
- مش هقدر أخدها 🙏

---

## 👤 6) Taha Yasser Abdelrazek · 241009362

السلام عليكم Taha 👋
تاسكاتك (**Warehouse→Dispatcher bridge**):

• **T24** — **18 Pick & pack** `/warehouse/pick-pack` (`Scan 45 packs; seal 3 cartons` — **مفيش barcode حقيقي**, pick list + checkbox + validation, `Complete packing`→19, SnackBar, `PickLine`).
• **T25** — **19 Dispatch-ready confirmation** `/warehouse/dispatch-ready` (`SH-1104-27 → staging D-02`, `3 cartons/8.4 kg`, `Send to dispatch queue`→21, in-memory, SnackBar).
• **T26** — **20 Fleet control** `/dispatcher/fleet` (`CAI-214`, service, exceptions, `21.4°C`, `Deliveries nav→21`, `Courier call/telemetry` static, states).
• **T27** — **21 Assignment queue** `/dispatcher/queue` (submitted/dispatch-ready, `Select SH-1104-27 / order #0842`, `Assign shipment`→22, monitor delayed, in-memory reassign, empty/loading/error).

**Screens:** 18, 19, 20, 21. 
**Deliverable:** 4 شاشات + tests + PR.

📊 **Poll (WhatsApp):** "Taha، تاسكاتك T24,T25,T26,T27 (18–21 Warehouse+Dispatcher) مظبوطة؟"
- تمام، هاخدها ✅
- عايز أعيد التوزيع 🔄
- مش هقدر أخدها 🙏

---

## 👤 7) Tasnim Arafat Abobakr · 241009305

السلام عليكم Tasnim 👋
تاسكاتك (**Dispatcher→Driver bridge**):

• **T28** — **22 Shipment assignment** `/dispatcher/assignment` (driver + run `Ahmed Hassan / CAI-214`, **form + validation**, `Confirm assignment`→23 **مرة واحدة**, SnackBar).
• **T29** — **23 Route plan** `/dispatcher/route-plan` (`Release CE-04 / Cairo East`, `3 stops/47 km`, `Release route to driver`→24, **مفيش live maps**, SnackBar).
• **T30** — **24 Shipment monitoring** `/dispatcher/monitoring` (`ETA 12:15`, `cargo 21.4°C`, lifecycle, `Courier call/telemetry` static, `#BS-261104-0842`, states).
• **T31** — **25 Today dashboard** `/driver/dashboard` (next stop, COD, `CAI-214 · Cairo East`, `Open current stop`→27, `View route`→26, nav, states).
• **T32** — **26 Assigned route** `/driver/route` (`3 stops/47 km`, stop sequence dynamic, current + remaining, **مفيش live maps**, `Continue to next stop`→26 after 30, states).

**Screens:** 22, 23, 24, 25, 26. 
**Deliverable:** 5 شاشات + tests + PR.

📊 **Poll (WhatsApp):** "Tasnim، تاسكاتك T28,T29,T30,T31,T32 (22–26 Dispatcher+Driver) مظبوطة؟"
- تمام، هاخدها ✅
- عايز أعيد التوزيع 🔄
- مش هقدر أخدها 🙏

---

## 👤 8) Zeinab Hesham Mohamed · 241008633

السلام عليكم Zeinab 👋
تاسكاتك (**Driver lane + Polish + Docs + Submission**):

• **T33** — **27 Current stop** `/driver/current-stop` (navigation overview / `Al Shifa Pharmacy`, recipient, `I've arrived`→28, back).
• **T34** — **28 Delivery details** `/driver/delivery-details` (recipient + manifest `45 packs/3 cartons/8.4 kg` + cash `COD EGP 4,050`, `Collect proof of delivery`→29, **form + validation**, record problem → `Exception`/`Problem Reported` + SnackBar in-memory).
• **T35** — **29 Proof of delivery** `/driver/proof-of-delivery` (`Signature + seals + EGP 4,050`, signature **UI mock**, `Confirm delivery & cash`→30 **مرة واحدة**, `ProofOfDelivery`, SnackBar).
• **T36** — **30 Completed receipt** `/driver/completed-receipt` (`Delivered 12:08 / next stop`, receipt, →`Delivered`, **same order updates pharmacy history+tracking**, `Continue to next stop`→26).
• **T37** — animations: `Hero`, `AnimatedContainer`, page transitions, splash, reduced-motion.
• **T38** — empty/loading/error states + `errorBuilder` + **no overflow 320×480 / 800×600 / text 1.5**.
• **T39** — `dart format` + **`flutter analyze` zero** + **`flutter test` green** + **`flutter build apk`** + no `print`.
• **T40** — **Git**: shared public repo, `main`, feature branch + **PR per task**, meaningful commits, every member own commits, `flutter clean`, no `build/`, **README** (app desc + screenshots + how to run).
• **T41** — **1.1 Phase 1 Updates**: summary + changelog + justify any change.
• **T42** — **1.2 Project Structure**: `lib/` tree + explanation (`find lib` output).
• **T43** — **1.3 Screens Mapping**: 30 screens → file → route + **side-by-side screenshot design vs app** (`docs/screenshots/`).
• **T44** — **1.4 Team Task Distribution**: 8 members name+ID + screens/widgets/features + per-member discussion checklist.
• **T45** — **Submission**: `Group[No]_Phase2.pdf` + public repo link/zip + `flutter clean` + no `build/` + optional 1–3 min recording/APK.

**Screens:** 27, 28, 29, 30 + polish + docs. 
**Deliverable:** 4 شاشات + analyze/test/build + git + Part 1 (1.1–1.4) + submission package + PR.

📊 **Poll (WhatsApp):** "Zeinab، تاسكاتك T33–T36 + T37–T45 (27–30 + polish + docs + submission) مظبوطة؟"
- تمام، هاخدها ✅
- عايز أعيد التوزيع 🔄
- مش هقدر أخدها 🙏

---

## ملاحظات بسيطة للكل

• **Bershama** (مش "Beshama"). 
• مفيش backend/API/database؛ البيانات **mock في Dart**. 
• **تاسكاتك مكتوبة ومحددة** — لو حاجة مش واضحة قول على طول. 
• **Poll**: رد بـ "تمام ✅" أو "عايز أعيد التوزيع 🔄" أو "مش هقدر 🙏". 
• **الفريق ناقص واحد (Rana مسحت)** → التاسكات الأخيرة (T37–T45) تتقسم لو حد فاضي. 
• الخطة الكاملة (بالإنجليزي): `docs/superpowers/plans/2026-11-28-bershama-phase2-flutter-ui.md`. 
• **التنفيذ بالـ subagents** لما تردوا وتقول "ابدأ". 
