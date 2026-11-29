# Design screenshots (Part 1 §1.3)

`design/NN-slug.png` = the **real Figma screen**, exported from your Figma file (`v807f91eFRfLMrX6VWxm4Y`, Page `0:1`) at scale 1 (390×844, Android). These are the **design side** of every §1.3 side-by-side pair. Save the running app's screenshot as `app/NN-slug.png` and pair them in the PDF.

| # | Figma screen (frame name) | Node id | Design PNG | Flutter file | Route |
|---|---|---|---|---|---|
| 01 | `01 Common · 01 Branded splash` | `18:4` | `design/01-branded-splash.png` | `lib/features/common/splash_screen.dart` | `/splash` |
| 02 | `01 Common · 02 Sign in` | `11:11507` | `design/02-sign-in.png` | `lib/features/common/sign_in_screen.dart` | `/sign-in` |
| 03 | `01 Common · 03 Role selection` | `11:11552` | `design/03-role-selection.png` | `lib/features/common/role_selection_screen.dart` | `/role-selection` |
| 04 | `01 Common · 04 Notifications` | `11:11613` | `design/04-notifications.png` | `lib/features/common/notifications_screen.dart` | `/notifications` |
| 05 | `01 Common · 05 Account and security` | `11:11698` | `design/05-account-and-security.png` | `lib/features/common/account_security_screen.dart` | `/account` |
| 06 | `02 Pharmacy · 06 Dashboard` | `11:11789` | `design/06-pharmacy-dashboard.png` | `lib/features/pharmacy/pharmacy_shell.dart` | `/pharmacy/dashboard` |
| 07 | `02 Pharmacy · 07 Medicine catalog` | `11:11867` | `design/07-medicine-catalog.png` | `lib/features/pharmacy/medicine_catalog_screen.dart` (stub) | `/pharmacy/catalog` |
| 08 | `02 Pharmacy · 08 Medicine detail` | `11:11951` | `design/08-medicine-detail.png` | `lib/features/pharmacy/medicine_detail_screen.dart` (stub) | `/pharmacy/medicine-detail` |
| 09 | `02 Pharmacy · 09 Cart` | `11:12008` | `design/09-cart.png` | `lib/features/pharmacy/cart_screen.dart` (stub) | `/pharmacy/cart` |
| 10 | `02 Pharmacy · 10 Checkout` | `11:12072` | `design/10-checkout.png` | `lib/features/pharmacy/checkout_screen.dart` (stub) | `/pharmacy/checkout` |
| 11 | `02 Pharmacy · 11 Order confirmation` | `11:12134` | `design/11-order-confirmation.png` | `lib/features/pharmacy/order_confirmation_screen.dart` (stub) | `/pharmacy/order-confirmation` |
| 12 | `02 Pharmacy · 12 Order list` | `11:12201` | `design/12-order-list.png` | `lib/features/pharmacy/order_list_screen.dart` (stub) | `/pharmacy/orders` |
| 13 | `02 Pharmacy · 13 Order and tracking` | `11:12285` | `design/13-order-and-tracking.png` | `lib/features/pharmacy/order_tracking_screen.dart` (stub) | `/pharmacy/order-tracking` |
| 14 | `03 Warehouse · 14 Operational dashboard` | `11:12383` | `design/14-warehouse-dashboard.png` | `lib/features/warehouse/warehouse_shell.dart` | `/warehouse/dashboard` |
| 15 | `03 Warehouse · 15 Inventory` | `11:12493` | `design/15-inventory.png` | `lib/features/warehouse/inventory_screen.dart` (stub) | `/warehouse/inventory` |
| 16 | `03 Warehouse · 16 Batch and FEFO` | `11:12587` | `design/16-batch-and-fefo.png` | `lib/features/warehouse/batch_fefo_screen.dart` (stub) | `/warehouse/batch-fefo` |
| 17 | `03 Warehouse · 17 Incoming receiving` | `11:12657` | `design/17-incoming-receiving.png` | `lib/features/warehouse/incoming_receiving_screen.dart` (stub) | `/warehouse/incoming-receiving` |
| 18 | `03 Warehouse · 18 Pick and pack` | `11:12738` | `design/18-pick-and-pack.png` | `lib/features/warehouse/pick_pack_screen.dart` (stub) | `/warehouse/pick-pack` |
| 19 | `03 Warehouse · 19 Dispatch-ready confirmation` | `11:12831` | `design/19-dispatch-ready.png` | `lib/features/warehouse/dispatch_ready_screen.dart` (stub) | `/warehouse/dispatch-ready` |
| 20 | `04 Dispatcher · 20 Fleet control` | `11:12912` | `design/20-fleet-control.png` | `lib/features/dispatcher/dispatcher_shell.dart` | `/dispatcher/fleet` |
| 21 | `04 Dispatcher · 21 Assignment queue` | `11:13016` | `design/21-assignment-queue.png` | `lib/features/dispatcher/assignment_queue_screen.dart` (stub) | `/dispatcher/queue` |
| 22 | `04 Dispatcher · 22 Shipment assignment` | `11:13095` | `design/22-shipment-assignment.png` | `lib/features/dispatcher/shipment_assignment_screen.dart` (stub) | `/dispatcher/assignment` |
| 23 | `04 Dispatcher · 23 Route plan` | `11:13172` | `design/23-route-plan.png` | `lib/features/dispatcher/route_plan_screen.dart` (stub) | `/dispatcher/route-plan` |
| 24 | `04 Dispatcher · 24 Shipment monitoring` | `11:13273` | `design/24-shipment-monitoring.png` | `lib/features/dispatcher/shipment_monitoring_screen.dart` (stub) | `/dispatcher/monitoring` |
| 25 | `05 Driver · 25 Today dashboard` | `11:13337` | `design/25-driver-dashboard.png` | `lib/features/driver/driver_shell.dart` | `/driver/dashboard` |
| 26 | `05 Driver · 26 Assigned route` | `11:13413` | `design/26-assigned-route.png` | `lib/features/driver/assigned_route_screen.dart` (stub) | `/driver/route` |
| 27 | `05 Driver · 27 Current stop` | `11:13522` | `design/27-current-stop.png` | `lib/features/driver/current_stop_screen.dart` (stub) | `/driver/current-stop` |
| 28 | `05 Driver · 28 Delivery details` | `11:13609` | `design/28-delivery-details.png` | `lib/features/driver/delivery_details_screen.dart` (stub) | `/driver/delivery-details` |
| 29 | `05 Driver · 29 Proof of delivery` | `11:13680` | `design/29-proof-of-delivery.png` | `lib/features/driver/proof_of_delivery_screen.dart` (stub) | `/driver/proof-of-delivery` |
| 30 | `05 Driver · 30 Completed receipt` | `11:13744` | `design/30-completed-receipt.png` | `lib/features/driver/completed_receipt_screen.dart` (stub) | `/driver/completed-receipt` |

**Extra design file from your export:** `00 Start Screen.svg` (not on Figma Page 1 as a named frame; same image as node `18:4`) — used as the splash art in `assets/images/figma-export/start-screen.png`.

**Supporting boards (not screens):** `06 Design System`, `07 User Flow`, `08 Interactive Prototype` — see `docs/FIGMA_FIDELITY.md`.
