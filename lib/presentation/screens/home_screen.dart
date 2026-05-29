import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/canvas/canvas_widget.dart';
import '../widgets/components/top_bar.dart';
import '../widgets/components/status_bar.dart';
import '../widgets/components/output_pane.dart';
import '../widgets/drawers/left_drawer_widget.dart';
import '../widgets/drawers/right_drawer_widget.dart';
import '../../presentation/providers/simulation_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final simState = ref.watch(simulationProvider);

    return Scaffold(
      body: SafeArea(
        // SafeArea prevents content from going behind status bar
        child: Column(
          children: [
            // Top bar - drawn first, on top layer
            const TopBar(),

            // Canvas area and other content in expanded section
            Expanded(
              child: Stack(
                children: [
                  // Canvas area (background)
                  CanvasWidget(),

                  // Status bar (overlay at bottom)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: const StatusBar(),
                  ),

                  // Left drawer (overlay)
                  const LeftDrawerWidget(),

                  // Right drawer (overlay)
                  const RightDrawerWidget(),

                  // Output pane (overlay at bottom)
                  OutputPane(
                    outputMessages: simState.outputMessages,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
