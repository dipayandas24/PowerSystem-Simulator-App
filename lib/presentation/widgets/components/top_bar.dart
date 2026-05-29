import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/ui_state_provider.dart';

class TopBar extends ConsumerWidget {
  const TopBar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(uiStateProvider);

    return Container(
      color: AppTheme.surfaceContainerHigh,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          // Left Drawer Toggle
          SizedBox(
            width: 56,
            height: 56,
            child: IconButton(
              onPressed: () {
                ref.read(uiStateProvider.notifier).toggleLeftDrawer();
              },
              tooltip: uiState.leftDrawerOpen
                  ? 'Close Menu'
                  : 'Open Menu',
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  uiState.leftDrawerOpen
                      ? Icons.close_rounded
                      : Icons.menu_rounded,
                  key: ValueKey(uiState.leftDrawerOpen),
                  color: AppTheme.onSurfaceColor,
                  size: 28,
                ),
              ),
            ),
          ),

          const SizedBox(width: 6),

          // App Logo
          ClipOval(
            child: Image.asset(
              'assets/icons/AppLogoCircular.png',
              width: 34,
              height: 34,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(width: 10),

          // App Title
          Expanded(
            child: RichText(
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                children: [
                  TextSpan(
                    text: 'Vidyutik ',
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  TextSpan(
                    text: 'Urja ',
                    style: TextStyle(
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                  TextSpan(
                    text: 'Prabaha',
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Right Drawer Toggle
          SizedBox(
            width: 56,
            height: 56,
            child: IconButton(
              onPressed: () {
                ref.read(uiStateProvider.notifier).toggleRightDrawer();
              },
              tooltip: uiState.rightDrawerOpen
                  ? 'Close Properties'
                  : 'Open Properties',
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  uiState.rightDrawerOpen
                      ? Icons.close_rounded
                      : Icons.tune_rounded,
                  key: ValueKey(uiState.rightDrawerOpen),
                  color: AppTheme.onSurfaceColor,
                  size: 28,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}