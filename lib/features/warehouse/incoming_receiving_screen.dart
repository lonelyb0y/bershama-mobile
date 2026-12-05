import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/status_chip.dart';
import 'warehouse_ui.dart';

class IncomingReceivingScreen extends StatefulWidget {
  const IncomingReceivingScreen({super.key});

  @override
  State<IncomingReceivingScreen> createState() =>
      _IncomingReceivingScreenState();
}

class _IncomingReceivingScreenState extends State<IncomingReceivingScreen> {
  bool _received = false;

  Future<void> _receive() async {
    final confirmed = await confirmWarehouseAction(
      context,
      title: 'Confirm shipment receipt?',
      message:
          'Record ${AppConstants.sharedPoPacks} counted packs for ${AppConstants.sharedPoId}. Stock will await quality release.',
      action: 'Confirm receipt',
    );
    if (confirmed && mounted) setState(() => _received = true);
  }

  @override
  Widget build(BuildContext context) => WarehousePage(
    title: 'Receive shipment',
    subtitle: '${AppConstants.sharedPoId} · Dock 02',
    action: AppButton(
      label: _received
          ? 'Received · Awaiting QA release'
          : 'Confirm receipt · ${AppConstants.sharedPoPacks} packs',
      onPressed: _received ? null : _receive,
    ),
    body: ListView(
      padding: warehouseInset,
      children: [
        const AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WarehousePair('Supplier', 'Cairo Pharma Supply (demo)'),
              WarehousePair('Purchase order', 'PO-261101-038'),
              WarehousePair('Arrived', '04 Nov 2026 · 08:40'),
              SizedBox(height: AppSpacing.sm),
              StatusChip(
                label: '3 SKUs · 900 / 900 packs counted',
                color: AppColors.delivered,
              ),
            ],
          ),
        ),
        warehouseGap,
        Row(
          children: [
            Expanded(
              child: Text(
                'Receiving checks',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const Text('3 / 3 complete'),
          ],
        ),
        warehouseGap,
        const AppCard(
          child: Column(
            children: [
              WarehouseCheck(
                title: 'Quantity matched',
                description: 'Panadol 400 · Augmentin 200 · Glucophage 300',
                badge: StatusChip(
                  label: 'Verified',
                  color: AppColors.delivered,
                ),
              ),
              Divider(),
              WarehouseCheck(
                title: 'Batch & expiry scanned',
                description: 'PND-2610 · AUG-2607 · GLU-2611',
                badge: StatusChip(
                  label: 'Verified',
                  color: AppColors.delivered,
                ),
              ),
              Divider(),
              WarehouseCheck(
                title: 'Packaging & temperature',
                description: 'Intact seals · 21.2°C · Ambient range 15–25°C',
                badge: StatusChip(
                  label: 'Verified',
                  color: AppColors.delivered,
                ),
              ),
            ],
          ),
        ),
        warehouseGap,
        const AppCard(
          child: Column(
            children: [
              WarehousePair('Earliest received expiry', '31 Jul 2028'),
              WarehousePair('Put-away zone', 'QA release → Ambient A / B'),
            ],
          ),
        ),
        warehouseGap,
        WarehouseNote(
          _received
              ? 'Receipt recorded · Quality release pending'
              : 'Stock is not yet available to promise',
          'This inbound demo receipt is separate from order fulfilment. Available stock does not change before QA release.',
        ),
      ],
    ),
  );
}
