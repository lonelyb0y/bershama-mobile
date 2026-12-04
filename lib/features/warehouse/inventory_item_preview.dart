import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../models/medicine.dart';
import 'warehouse_stock.dart';
import 'warehouse_ui.dart';

String _copy(BuildContext context, String english, String arabic) =>
    Localizations.localeOf(context).languageCode == 'ar' ? arabic : english;

/// Shows a local, illustrative carton, without editing the selected stock.
Future<void> showInventoryItemPreview(BuildContext context, Medicine medicine) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    showDragHandle: false,
    builder: (_) => _InventoryItemPreview(medicine: medicine),
  );
}

class _InventoryItemPreview extends StatefulWidget {
  const _InventoryItemPreview({required this.medicine});

  final Medicine medicine;

  @override
  State<_InventoryItemPreview> createState() => _InventoryItemPreviewState();
}

class _InventoryItemPreviewState extends State<_InventoryItemPreview> {
  static const _initialYaw = -0.42;
  static const _initialPitch = -0.31;
  static const _turnStep = math.pi / 9;

  double _yaw = _initialYaw;
  double _pitch = _initialPitch;

  void _turn(double yaw, [double pitch = 0]) => setState(() {
    _yaw += yaw;
    _pitch = (_pitch + pitch).clamp(-math.pi / 2, math.pi / 2);
  });

  void _reset() => setState(() {
    _yaw = _initialYaw;
    _pitch = _initialPitch;
  });

  @override
  Widget build(BuildContext context) {
    final medicine = widget.medicine;
    final theme = Theme.of(context);
    final sku = medicine.sku;
    final stock = stockCount(medicine.availablePacks);
    final title = _copy(
      context,
      'Mock 3D carton preview',
      'معاينة تجريبية للعبوة ثلاثية الأبعاد',
    );
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title, style: theme.textTheme.titleLarge),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                  tooltip: _copy(context, 'Close preview', 'إغلاق المعاينة'),
                ),
              ],
            ),
            Text(stockName(medicine), style: theme.textTheme.titleMedium),
            Text(_copy(context, 'SKU: $sku', 'رمز الصنف: $sku')),
            Text(
              _copy(
                context,
                'Available packs: $stock',
                'العبوات المتاحة: $stock',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: ColoredBox(
                color: theme.colorScheme.surfaceContainerHighest,
                child: GestureDetector(
                  key: const ValueKey('inventory-carton'),
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onPanUpdate: (event) =>
                      _turn(event.delta.dx * 0.012, -event.delta.dy * 0.012),
                  child: ExcludeSemantics(
                    child: _Carton(
                      medicine: medicine,
                      yaw: _yaw,
                      pitch: _pitch,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              _copy(
                context,
                'Drag the carton or use the rotation buttons.',
                'اسحب العبوة أو استخدم أزرار التدوير.',
              ),
              style: theme.textTheme.bodySmall,
            ),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                IconButton(
                  onPressed: () => _turn(-_turnStep),
                  icon: const Icon(Icons.rotate_left),
                  tooltip: _copy(context, 'Rotate left', 'تدوير إلى اليسار'),
                ),
                IconButton(
                  onPressed: () => _turn(_turnStep),
                  icon: const Icon(Icons.rotate_right),
                  tooltip: _copy(context, 'Rotate right', 'تدوير إلى اليمين'),
                ),
                IconButton(
                  onPressed: _reset,
                  icon: const Icon(Icons.restart_alt),
                  tooltip: _copy(
                    context,
                    'Reset rotation',
                    'إعادة ضبط التدوير',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Six planar surfaces in one coordinate space, viewed through a perspective
/// camera. Widget faces allow artwork and text to use the same projection.
class _Carton extends StatelessWidget {
  const _Carton({
    required this.medicine,
    required this.yaw,
    required this.pitch,
  });

  final Medicine medicine;
  final double yaw;
  final double pitch;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      height: 184,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = math.min(constraints.maxWidth, 256) * 0.58;
          final h = w * 0.62;
          final d = w * 0.35;
          final camera = Matrix4.identity()
            ..setEntry(3, 2, -1 / (w * 3.5))
            ..rotateX(pitch)
            ..rotateY(yaw);

          Widget? face(
            double width,
            double height, {
            double x = 0,
            double y = 0,
            double z = 0,
            double yaw = 0,
            double pitch = 0,
            required Color color,
            Widget? label,
            Key? key,
          }) {
            final transform = Matrix4.copy(camera)
              ..translateByDouble(x, y, z, 1)
              ..rotateY(yaw)
              ..rotateX(pitch);
            final topLeft = MatrixUtils.transformPoint(
              transform,
              Offset(-width / 2, -height / 2),
            );
            final across =
                MatrixUtils.transformPoint(
                  transform,
                  Offset(width / 2, -height / 2),
                ) -
                topLeft;
            final down =
                MatrixUtils.transformPoint(
                  transform,
                  Offset(-width / 2, height / 2),
                ) -
                topLeft;
            // For a convex box, only forward-winding faces can be seen.
            if (across.dx * down.dy - across.dy * down.dx <= 0) return null;
            return Transform(
              key: key,
              alignment: Alignment.center,
              transform: transform,
              child: Container(
                width: width,
                height: height,
                decoration: BoxDecoration(
                  color: color,
                  border: Border.all(color: colors.outline, width: 0.7),
                ),
                alignment: Alignment.center,
                child: label,
              ),
            );
          }

          final fallback = Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Text(
              medicine.name,
              textAlign: TextAlign.center,
              textScaler: TextScaler.noScaling,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          );
          final faces = [
            face(
              w,
              h,
              z: d / 2,
              key: const ValueKey('inventory-carton-front'),
              color: colors.primaryContainer,
              label: medicine.photoAsset.isEmpty
                  ? fallback
                  : Padding(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      child: Image.asset(
                        medicine.photoAsset,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => fallback,
                      ),
                    ),
            ),
            face(w, h, z: -d / 2, yaw: math.pi, color: colors.primaryContainer),
            face(d, h, x: w / 2, yaw: math.pi / 2, color: colors.primary),
            face(d, h, x: -w / 2, yaw: -math.pi / 2, color: colors.primary),
            face(w, d, y: -h / 2, pitch: math.pi / 2, color: colors.surface),
            face(w, d, y: h / 2, pitch: -math.pi / 2, color: colors.surface),
          ];
          return Stack(
            alignment: Alignment.center,
            fit: StackFit.loose,
            children: [const SizedBox.expand(), ...faces.nonNulls],
          );
        },
      ),
    );
  }
}
