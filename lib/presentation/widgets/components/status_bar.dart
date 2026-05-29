import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/ui_state_provider.dart';

class StatusBar extends ConsumerWidget {
  const StatusBar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(uiStateProvider);

    return Container(
      color: AppTheme.surfaceContainerLow,
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              uiState.statusMessage,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.onSurfaceVariant,
                  ),
            ),
          ),
          IconButton(
            icon: Icon(
              uiState.outputPaneOpen ? Icons.arrow_downward : Icons.arrow_upward,
              color: AppTheme.primaryColor,
              size: 20,
            ),
            onPressed: () {
              ref.read(uiStateProvider.notifier).toggleOutputPane();
            },
          ),
        ],
      ),
    );
  }
}
