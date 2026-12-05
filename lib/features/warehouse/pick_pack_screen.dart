import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/order_status.dart';
import 'warehouse_stock.dart';
import 'warehouse_ui.dart';

class PickPackScreen extends StatefulWidget {
  const PickPackScreen({super.key, required this.orderId});
  final String? orderId;

  @override
  State<PickPackScreen> createState() => _PickPackScreenState();
}

class _PickPackScreenState extends State<PickPackScreen> {
  Map<String, int>? _reviewedLines;
  final _verified = <String, int>{};
  bool _sealsVerified = false;
  String? _latest;

  void _verify(Map<String, int> lines, String medicineId, int packs) {
    setState(() {
      if (!identical(_reviewedLines, lines)) {
        _reviewedLines = lines;
        _verified.clear();
        _sealsVerified = false;
      }
      if (_verified.containsKey(medicineId)) {
        _verified.remove(medicineId);
        _sealsVerified = false;
        _latest = null;
      } else {
        _verified[medicineId] = packs;
        _latest = medicineId;
      }
    });
  }

  void _openDispatch(String id) => Navigator.of(context)
      .pushNamed(AppRoutes.dispatchReady, arguments: AppRoutes.orderArgs(id));

  @override
  Widget build(BuildContext context) {
    final repository = context.watch<OrderRepository>();
    final id = widget.orderId;
    final order = id == null ? null : repository.byId(id);
    if (order == null) {
      return const WarehouseUnavailable(
        title: 'Order not found',
        message: 'Open an order from the warehouse overview.',
        route: AppRoutes.warehouseDashboard,
      );
    }
    if (order.id != AppConstants.sharedOrderId) {
      return const WarehouseUnavailable(
        title: 'Picking unavailable',
        message: 'Only the shared demo order can be picked and packed.',
        route: AppRoutes.warehouseDashboard,
      );
    }
    final packed = order.lifecycle != OrderLifecycle.submitted;
    final lines = repository.linePacks;
    final currentReview = identical(_reviewedLines, lines);
    final verified = packed
        ? lines
        : currentReview
        ? _verified
        : const <String, int>{};
    final sealsVerified = packed || (currentReview && _sealsVerified);
    final scanned = verified.values.fold(0, (total, packs) => total + packs);
    final plans = {
      for (final line in lines.entries)
        line.key: switch (stockMedicine(line.key)) {
          final medicine? => fefoPlan(medicine, line.value),
          null => null,
        },
    };
    String? nextScan;
    for (final id in lines.keys) {
      if (!verified.containsKey(id) && plans[id] != null) {
        nextScan = id;
        break;
      }
    }
    final allVerified = verified.length == lines.length && lines.isNotEmpty;
    return WarehousePage(
      title: 'Pick & pack',
      subtitle: '${order.id} · ${order.pharmacyName}',
      action: AppButton(
        label: packed
            ? 'View packed shipment'
            : 'Complete packing · ${order.cartons} ${order.cartons == 1 ? 'carton' : 'cartons'}',
        onPressed: packed
            ? () => _openDispatch(order.id)
            : allVerified && sealsVerified
            ? () {
                if (repository.completePacking(
                  order.id,
                  verifiedPacks: verified,
                  sealsVerified: sealsVerified,
                )) {
                  _openDispatch(order.id);
                } else {
                  showAppSnackBar(
                    context,
                    'Order changed. Verify the current quantities and seals.',
                  );
                }
              }
            : null,
      ),
      body: ListView(
        padding: warehouseInset,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: StatusChip(
                    label: '$scanned / ${order.packCount} packs scanned',
                    color: allVerified
                        ? AppColors.delivered
                        : AppColors.primaryBlue,
                  ),
                ),
              ),
              Text('${verified.length} / ${lines.length} lines'),
            ],
          ),
          warehouseGap,
          AppCard(
            onTap: packed || nextScan == null
                ? null
                : () {
                    final sku = nextScan!;
                    _verify(lines, sku, lines[sku]!);
                  },
            child: Column(
              children: [
                WarehouseCheck(
                  icon: Icons.qr_code_scanner,
                  title: 'Scan pack or bin barcode',
                  description: !currentReview || _latest == null
                      ? 'Tap to simulate scanning the next FEFO line'
                      : 'Latest: $_latest · Match verified',
                  badge: const SizedBox.shrink(),
                ),
                const SizedBox(height: AppSpacing.sm),
                const SizedBox(
                  width: AppSpacing.actionHeight * 3,
                  height: AppSpacing.xxxl,
                  child: CustomPaint(painter: _SampleBarcode()),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'BS2611040842 · SAMPLE BARCODE',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          warehouseGap,
          Text(
            'FEFO picking checklist',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final line in lines.entries) ...[
            warehouseGap,
            AppCard(
              onTap: packed || plans[line.key] == null
                  ? null
                  : () => _verify(lines, line.key, line.value),
              child: WarehouseCheck(
                title: stockMedicine(line.key)?.name ?? line.key,
                description:
                    plans[line.key]
                        ?.map(
                          (item) =>
                              '${item.batch.lot} · ${item.batch.bin} · ${item.packs} packs',
                        )
                        .join('\n') ??
                    'Not enough eligible stock to pick this line',
                icon: verified.containsKey(line.key)
                    ? Icons.check_circle_outline
                    : Icons.radio_button_unchecked,
                badge: StatusChip(
                  label: '${verified[line.key] ?? 0} / ${line.value}',
                  color: verified.containsKey(line.key)
                      ? AppColors.delivered
                      : AppColors.slate,
                ),
              ),
            ),
          ],
          warehouseGap,
          AppCard(
            onTap: !packed && allVerified
                ? () => setState(() => _sealsVerified = !_sealsVerified)
                : null,
            child: WarehouseCheck(
              title: 'Verify carton seals',
              description: allVerified
                  ? '${order.cartons} cartons · ${order.weightKg.toStringAsFixed(2)} kg · Ambient'
                  : 'Verify each FEFO line before checking seals.',
              icon: sealsVerified
                  ? Icons.verified_user_outlined
                  : Icons.radio_button_unchecked,
              badge: StatusChip(
                label: sealsVerified ? 'QC passed' : 'Pending',
                color: sealsVerified ? AppColors.delivered : AppColors.slate,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SampleBarcode extends CustomPainter {
  const _SampleBarcode();

  @override
  void paint(Canvas canvas, Size size) {
    const widths = [
      2,
      1,
      3,
      1,
      2,
      4,
      1,
      2,
      3,
      1,
      1,
      4,
      2,
      2,
      1,
      3,
      2,
      1,
      3,
      1,
      2,
      4,
      2,
      1,
      2,
      3,
      1,
      2,
    ];
    final unit = size.width / widths.fold(0, (total, width) => total + width);
    final paint = Paint()..color = AppColors.primaryBlue;
    var x = 0.0;
    for (var i = 0; i < widths.length; i++) {
      final width = widths[i] * unit;
      if (i.isEven) {
        canvas.drawRect(Rect.fromLTWH(x, 0, width, size.height), paint);
      }
      x += width;
    }
  }

  @override
  bool shouldRepaint(covariant _SampleBarcode oldDelegate) => false;
}
