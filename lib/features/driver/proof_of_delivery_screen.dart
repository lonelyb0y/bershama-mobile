import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';

import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/order_status.dart';
import 'driver_ui.dart';

/// Screen 29 — submitted proof form. No check is assumed or pre-verified.
class DriverProofOfDeliveryScreen extends StatefulWidget {
  const DriverProofOfDeliveryScreen({super.key, required this.orderId});
  final String? orderId;

  @override
  State<DriverProofOfDeliveryScreen> createState() =>
      _DriverProofOfDeliveryScreenState();
}

class _DriverProofOfDeliveryScreenState
    extends State<DriverProofOfDeliveryScreen> {
  final _recipient = TextEditingController();
  final _cash = TextEditingController();
  bool _cartonsConfirmed = false;
  bool _cashConfirmed = false;
  bool _signatureConfirmed = false;

  @override
  void dispose() {
    _recipient.dispose();
    _cash.dispose();
    super.dispose();
  }

  void _confirmDelivery() {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final repository = context.read<OrderRepository>();
    final order = driverOrder(repository, widget.orderId);
    if (order == null || order.lifecycle != OrderLifecycle.dispatched) return;

    final recipient = _recipient.text.trim();
    final rawCash = _cash.text.trim();
    final amount = RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(rawCash)
        ? num.tryParse(rawCash)
        : null;
    final expected = order.cod ? order.totalEgp : 0;
    if (recipient.isEmpty ||
        !_cartonsConfirmed ||
        !_cashConfirmed ||
        !_signatureConfirmed ||
        amount == null ||
        amount != expected) {
      showDialog<void>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const LText('Incomplete proof'),
          scrollable: true,
          content: Text(
            'Enter the recipient, verify cartons and seals, confirm the '
            'sample signature and cash collection, and enter exactly '
            '${AppConstants.formatEgp(expected)}.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(),
              child: const LText('OK'),
            ),
          ],
        ),
      );
      return;
    }

    if (repository.confirmDelivery(
      order.id,
      recipient: recipient,
      sealsVerified: _cartonsConfirmed,
      signatureConfirmed: _signatureConfirmed,
      cashCollectedEgp: amount,
    )) {
      openRecordedReceipt(context, order.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repository = context.watch<OrderRepository>();
    final order = driverOrder(repository, widget.orderId);
    if (order == null) return const DriverDeliveryNotFound();
    final unavailable = driverDeliveryUnavailable(repository, order);
    if (unavailable != null) return unavailable;
    final assignment = repository.assignment;
    final expected = AppConstants.formatEgp(order.cod ? order.totalEgp : 0);
    final text = Theme.of(context).textTheme;

    return DriverPage(
      title: 'Proof of delivery',
      subtitle: '${order.pharmacyName} · ${order.id}',
      action: AppButton(
        label: 'Confirm delivery & cash collection',
        onPressed: _confirmDelivery,
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _recipient,
                decoration: InputDecoration(
                  labelText: context.tr('Recipient name'),
                  hintText: order.recipientName,
                  suffixIcon: const Icon(Icons.person_outline),
                ),
              ),
            ),
            DriverDeliveryOptions(orderId: order.id),
          ],
        ),
        driverGap,
        AppCard(
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              children: [
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _cartonsConfirmed,
                  onChanged: (value) =>
                      setState(() => _cartonsConfirmed = value ?? false),
                  title: Text(
                    '${order.cartons} of ${order.cartons} cartons received',
                  ),
                  subtitle: Text(
                    '${order.packCount} packs · Seals ${driverSeals(order)} intact',
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _cashConfirmed,
                  onChanged: (value) =>
                      setState(() => _cashConfirmed = value ?? false),
                  title: const LText('Cash payment collected'),
                  subtitle: Text('$expected · Count with recipient'),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _cash,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: context.tr('Cash collected (EGP)'),
                    hintText: context.tr('Enter amount without commas'),
                  ),
                ),
              ],
            ),
          ),
        ),
        driverGap,
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LText('Recipient signature', style: text.titleSmall),
              if (_signatureConfirmed) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Sample signature confirmed',
                  textAlign: TextAlign.center,
                  style: text.titleMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
              TextButton(
                onPressed: () =>
                    setState(() => _signatureConfirmed = !_signatureConfirmed),
                child: LText(
                  _signatureConfirmed ? 'Clear' : 'Use sample signature',
                ),
              ),
            ],
          ),
        ),
        driverGap,
        AppCard(
          child: Column(
            children: [
              DriverPair(
                'Recorded by',
                '${assignment?.driverId} · ${assignment?.vehicleId}',
              ),
              const DriverPair('Location', 'Nasr City · Delivery address'),
            ],
          ),
        ),
        driverGap,
        Text(
          'Demo consent: acknowledge receipt of the listed items and amount. '
          'No personal signature or payment is captured.',
          style: text.bodySmall,
        ),
      ],
    );
  }
}
