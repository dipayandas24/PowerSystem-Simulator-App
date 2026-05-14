import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/component.dart';
import '../providers/circuit_provider.dart';
import '../providers/zoom_pan_provider.dart';
import '../providers/app_provider.dart';
import '../widgets/circuit_canvas.dart';
import '../widgets/left_drawer.dart';
import '../widgets/right_panel.dart';
import '../widgets/top_bar.dart';
import '../widgets/bottom_status_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize with a sample circuit
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeSampleCircuit();
    });
  }

  void _initializeSampleCircuit() {
    final circuitNotifier =
        Provider.of<CircuitNotifier>(context, listen: false);

    // Create a sample circuit with a few components
    circuitNotifier.createNewCircuit('Sample Circuit');
    circuitNotifier.addComponent(ComponentType.generator);
    circuitNotifier.addComponent(ComponentType.busbar);
    circuitNotifier.addComponent(ComponentType.load);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TopBar(),
      body: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => CircuitNotifier()),
          ChangeNotifierProvider(create: (_) => ZoomPanNotifier()),
          ChangeNotifierProvider(create: (_) => AppNotifier()),
        ],
        child: Consumer2<AppNotifier, ZoomPanNotifier>(
          builder: (context, appNotifier, zoomPanNotifier, _) {
            return Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      // Left Drawer
                      if (appNotifier.isLeftDrawerOpen)
                        const LeftDrawer(),

                      // Canvas Area
                      const CircuitCanvas(),

                      // Right Panel
                      if (appNotifier.isRightPanelOpen)
                        const RightPanel(),
                    ],
                  ),
                ),

                // Bottom Status Bar
                const BottomStatusBar(),

                // Bottom Sheet (Simulation Results)
                if (appNotifier.isBottomSheetOpen)
                  Container(
                    color: const Color(0xFF333333),
                    padding: const EdgeInsets.all(16),
                    height: 200,
                    child: const Center(
                      child: Text(
                        'Simulation Results',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      drawer: _buildLeftDrawer(),
      endDrawer: _buildRightDrawer(),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildLeftDrawer() {
    return Consumer<AppNotifier>(
      builder: (context, appNotifier, _) {
        return Drawer(
          child: Container(
            color: const Color(0xFF444444),
            child: const LeftDrawer(),
          ),
        );
      },
    );
  }

  Widget _buildRightDrawer() {
    return Theme(
      data: Theme.of(context).copyWith(
        canvasColor: const Color(0xFF555555),
      ),
      child: Drawer(
        child: const RightPanel(),
      ),
    );
  }

  Widget? _buildFAB() {
    return null; // We'll use drawer buttons instead
  }
}
