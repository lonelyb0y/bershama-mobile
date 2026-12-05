import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/figma_screen_scaffold.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/order_status.dart';
import 'dispatcher_ui.dart';

class ShipmentMonitoringScreen extends StatelessWidget {
  const ShipmentMonitoringScreen({super.key, required this.orderId});

  final String? orderId;

  @override
  Widget build(BuildContext context) {
    final repository = context.watch<OrderRepository>();
    final order = dispatcherOrder(repository, orderId);
    if (order == null) return const DispatcherNotFound();
    final assignment = repository.assignment;
    final stage = order.lifecycle;
    final inTransit = stage == OrderLifecycle.dispatched;
    final sampleForecast = repository.hasSampleDeliveryForecast;
    final delivered = stage == OrderLifecycle.delivered;
    final exception = stage == OrderLifecycle.problemReported;
    final text = Theme.of(context).textTheme;
    return DispatcherPage(
      title: 'Shipment monitoring',
      subtitle:
          '${AppConstants.sharedShipmentId} · ${AppConstants.sharedRouteId}'
          '${inTransit && sampleForecast ? ' · Demo update 11:55' : ''}',
      body: ListView(
        padding: dispatcherInset,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              StatusChip(
                label: inTransit
                    ? order.status.label
                    : delivered || exception
                    ? stage.label
                    : 'Awaiting route release',
                color: exception
                    ? AppColors.exception
                    : delivered
                    ? AppColors.delivered
                    : AppColors.confirmed,
              ),
              if (inTransit && sampleForecast)
                const StatusChip(label: 'On time', color: AppColors.delivered),
            ],
          ),
          dispatcherGap,
          if (inTransit) ...[
            if (!sampleForecast) ...[
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DispatcherPair('Delivery window', repository.deliverySlot),
                    const Text(AppConstants.etaUnavailable),
                  ],
                ),
              ),
              dispatcherGap,
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (sampleForecast) ...[
                  const FigmaKpi(
                    label: 'Al Shifa ETA',
                    value: '12:15',
                    caption: '20 min · 6.8 km',
                  ),
                  const SizedBox(width: AppSpacing.md),
                ],
                const FigmaKpi(
                  label: 'Cargo temperature',
                  value: '21.4°C',
                  caption: 'Within 15–25°C',
                ),
              ],
            ),
            dispatcherGap,
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ambient cargo temperature', style: text.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  const _TemperatureChart(),
                  const DispatcherPair('11:20 · 21.1°C', '11:55 · 21.4°C'),
                ],
              ),
            ),
            dispatcherGap,
          ],
          if (assignment != null)
            AppCard(
              child: Column(
                children: [
                  DispatcherDetail(
                    icon: Icons.person_outline,
                    title: '${assignment.driverId} · ${assignment.vehicleId}',
                    description: inTransit
                        ? 'Next: ${order.pharmacyName}, $dispatcherDistrict'
                        : '${assignment.routeId} · ${AppConstants.sharedRouteName}',
                  ),
                  if (inTransit) ...[
                    const DispatcherPair(
                      'Route progress',
                      '1 of 3 stops delivered',
                    ),
                    DispatcherPair(
                      'Cargo seals',
                      '${order.cartons == 1 ? 'B2701' : 'B2701–B${2700 + order.cartons}'} · Intact',
                    ),
                  ] else if (delivered)
                    DispatcherPair('Received by', order.recipientName)
                  else if (exception)
                    DispatcherPair(
                      'Reported issue',
                      repository.problemReason ?? stage.label,
                    ),
                ],
              ),
            )
          else
            const AppCard(
              child: Text(
                'Monitoring starts after the shipment is assigned and the route is released.',
              ),
            ),
          if (inTransit && sampleForecast) ...[
            dispatcherGap,
            const AppCard(
              child: DispatcherDetail(
                icon: Icons.warning_amber_outlined,
                title: 'Traffic advisory · Nasr Road',
                description: 'Minor congestion detected at 11:47. No delivery-window breach expected.',
              ),
            ),
          ],
          dispatcherGap,
          Text(
            'Demo telemetry · No live vehicle or sensor connection',
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _TemperatureChart extends StatelessWidget {
  const _TemperatureChart();

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadius.sm),
    child: const SizedBox(
      width: double.infinity,
      height: 80,
      child: CustomPaint(painter: _TemperatureSketch()),
    ),
  );
}

class _TemperatureSketch extends CustomPainter {
  const _TemperatureSketch();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.infoTint);
    final line = Paint()
      ..color = AppColors.brightBlue
      ..strokeWidth = 3;
    const samples = [.79, .60, .83, .46, .55, .22, .36, .44, .16, .29, .20];
    Offset at(int i) =>
        Offset(size.width * i / (samples.length - 1), size.height * samples[i]);
    for (var i = 1; i < samples.length; i++) {
      canvas.drawLine(at(i - 1), at(i), line);
    }
  }

  @override
  bool shouldRepaint(covariant _TemperatureSketch oldDelegate) => false;
}
