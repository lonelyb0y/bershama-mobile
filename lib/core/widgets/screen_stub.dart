import 'package:flutter/material.dart';

import 'app_app_bar.dart';
import 'empty_state.dart';

/// Placeholder for screens not yet implemented in this base scaffold.
/// Keeps every registered route non-crashing. Replace per 1.3 mapping.
class ScreenStub extends StatelessWidget {
  const ScreenStub({super.key, required this.title, this.unknown});

  final String title;
  final String? unknown;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(title: title),
      body: EmptyState(
        icon: unknown != null ? Icons.search_off : Icons.construction_outlined,
        title: unknown != null ? 'Route not found' : 'Coming soon',
        message: unknown != null
            ? 'No screen registered for "$unknown".'
            : 'This screen is part of the team plan. Replace this stub.',
      ),
    );
  }
}
