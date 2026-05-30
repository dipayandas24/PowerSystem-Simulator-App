import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/constants.dart';
import '../../providers/ui_state_provider.dart';
import '../../providers/output_provider.dart';

class OutputPane extends ConsumerWidget {
  
  const OutputPane({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(uiStateProvider);
    final outputMessages = ref.watch(outputProvider);

    return AnimatedPositioned(
      bottom: uiState.outputPaneOpen ? 0 : -AppConstants.outputPaneHeight,
      left: 0,
      right: 0,
      duration: AppConstants.outputPaneAnimationDuration,
      child: Container(
        height: AppConstants.outputPaneHeight,
        color: AppTheme.inverseSurfaceColor,
        child: Column(
          children: [
            // Header
            Container(
              color: AppTheme.primaryColor,
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Text(
                    'Output Window',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: AppTheme.onPrimaryColor,
                        ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: IconButton(
                      icon: Icon(Icons.close, color: AppTheme.onPrimaryColor, size: 18),
                      onPressed: () {
                        ref.read(uiStateProvider.notifier).toggleOutputPane();
                      },
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ),

            // Output text
            Expanded(
              child: Container(
                color: AppTheme.surfaceContainerHighest,
                padding: const EdgeInsets.all(8),
                width: double.infinity,
                child: SingleChildScrollView(
                  child: Text(
                    outputMessages.join('\n'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.onSurfaceColor,
                          fontFamily: 'monospace',
                        ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
