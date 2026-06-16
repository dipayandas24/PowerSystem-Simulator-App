import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/constants.dart';
import '../../../domain/entities/power_component.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/ui_state_provider.dart';
import '../../../simulation/circuit_handler.dart';
import '../../providers/app_state_provider.dart';
import '../../../simulation/ybus_builder.dart';
import '../../../data/repositories/layout_repository.dart';
import '../../providers/output_provider.dart';
import '../../../simulation/results_formatter.dart';
import '../../widgets/dialogs/load_layout_dialog.dart';
import '../../pages/developers_info_page.dart';

class LeftDrawerWidget extends ConsumerWidget {
  const LeftDrawerWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(uiStateProvider);
    final leftOffset = uiState.leftDrawerOpen
        ? 0.0
        : -AppConstants.drawerWidth;

    return AnimatedPositioned(
      left: leftOffset,
      top: 0,
      bottom: 0,
      duration: AppConstants.drawerAnimationDuration,
      child: Container(
        width: AppConstants.drawerWidth,
        color: AppTheme.surfaceContainer,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Scrollable content area
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Text(
                        'Menu',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: AppTheme.onSurfaceColor,
                            ),
                      ),
                    ),

                    // Menu Buttons
                    // Menu Buttons
                    _MenuButton(
                      label: 'Save Layout',
                      icon: Icons.save_rounded,
                      onPressed: () async {
                        final controller =
                            TextEditingController();

                        final layoutName =
                            await showDialog<String>(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title:
                                  const Text('Save Layout'),
                              content: TextField(
                                controller: controller,
                                decoration:
                                    const InputDecoration(
                                  labelText:
                                      'Layout Name',
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(
                                      context,
                                    );
                                  },
                                  child:
                                      const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(
                                      context,
                                      controller.text.trim(),
                                    );
                                  },
                                  child:
                                      const Text('Save'),
                                ),
                              ],
                            );
                          },
                        );

                        if (layoutName == null ||
                            layoutName.isEmpty) {
                          return;
                        }

                        final appState =
                            ref.read(appStateProvider);

                        await LayoutRepository()
                            .saveLayout(
                          layoutName: layoutName,
                          components:
                              appState.components,
                          connections:
                              appState.connections,
                          componentCounters:
                              appState.componentCounters,
                          globalComponentId:
                              appState.globalComponentId,
                        );

                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          SnackBar(
                            content: Text(
                              'Layout "$layoutName" saved',
                            ),
                          ),
                        );
                      },
                    ),
                    _MenuButton(
                      label: 'Load Layout',
                      icon: Icons.folder_open_rounded,
                      onPressed: () async {
                        final repository =
                            LayoutRepository();

                        final layouts =
                            await repository
                                .getSavedLayouts();

                        if (layouts.isEmpty) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(
                            const SnackBar(
                              content: Text(
                                'No saved layouts found',
                              ),
                            ),
                          );
                          return;
                        }

                        final dialogResult =
                            await showDialog(
                          context: context,
                          builder: (_) =>
                              LoadLayoutDialog(
                            layouts: layouts,
                          ),
                        );

                        if (dialogResult == null) {
                          return;
                        }

                        if (dialogResult
                            is Map<String, dynamic>) {
                          if (dialogResult
                              .containsKey(
                            'delete',
                          )) {
                            final selected =
                                dialogResult[
                                    'delete']
                                as List;

                            for (final layout
                                in selected) {
                              await repository
                                  .deleteLayout(
                                layout,
                              );
                            }

                            ScaffoldMessenger.of(
                                    context)
                                .showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${selected.length} layout(s) deleted',
                                ),
                              ),
                            );

                            return;
                          }
                        }

                        final selected =
                            dialogResult['load'];

                        if (selected == null) {
                          return;
                        }

                        final data =
                            await repository
                                .loadLayout(
                          selected,
                        );

                        if (data == null) {
                          return;
                        }

                        ref
                            .read(appStateProvider.notifier)
                            .loadLayout(
                          components:
                              data['components'],
                          connections:
                              data['connections'],
                          componentCounters:
                              data['componentCounters'],
                          globalComponentId:
                              data['globalComponentId'],
                        );

                        final components =
                            data['components']
                                as List<PowerComponent>;

                        final output =
                            ref.read(
                          outputProvider.notifier,
                        );

                        output.clear();

                        output.addAll(
                          ResultsFormatter
                              .formatLayoutLoaded(
                            layoutName:
                                data['layoutName'],
                            totalComponents:
                                components.length,
                            totalConnections:
                                (data['connections']
                                        as List)
                                    .length,
                            generators:
                                components
                                    .where(
                                      (c) =>
                                          c.type ==
                                          'Generator',
                                    )
                                    .length,
                            busBars:
                                components
                                    .where(
                                      (c) =>
                                          c.type ==
                                          'BusBar',
                                    )
                                    .length,
                            loads:
                                components
                                    .where(
                                      (c) =>
                                          c.type ==
                                          'Load',
                                    )
                                    .length,
                            transmissionLines:
                                components
                                    .where(
                                      (c) =>
                                          c.type ==
                                          'Transmission-Line',
                                    )
                                    .length,
                            windGenerators:
                                components
                                    .where(
                                      (c) =>
                                          c.type ==
                                          'Wind-Generator',
                                    )
                                    .length,
                            faults:
                                components
                                    .where(
                                      (c) =>
                                          c.type ==
                                          'Fault',
                                    )
                                    .length,
                          ),
                        );

                        if (!ref
                            .read(uiStateProvider)
                            .outputPaneOpen) {
                          ref
                              .read(
                                  uiStateProvider
                                      .notifier)
                              .toggleOutputPane();
                        }

                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          SnackBar(
                            content: Text(
                              'Loaded "$selected"',
                            ),
                          ),
                        );
                      },
                    ),
                    _MenuButton(
                      label: 'Simulate',
                      icon: Icons.play_circle_outline_rounded,
                      onPressed: () {
                        final appState = ref.read(appStateProvider);

                        final circuit = CircuitHandler(
                          components: appState.components,
                          connections: appState.connections,
                        );

                        final buses = circuit.extractBuses();
                        final branches = circuit.extractBranches();
                        final network = circuit.getBusData();

                        final yBus = YBusBuilder(
                          buses: buses,
                          branches: branches,
                        ).build();

                        final output =
                            ref.read(outputProvider.notifier);

                        output.clear();

                        output.addAll(
                          ResultsFormatter.formatSimulationData(
                            buses: buses,
                            branches: branches,
                            network: network,
                            yBus: yBus,
                          ),
                        );

                        if (!ref.read(uiStateProvider).outputPaneOpen) {
                          ref
                              .read(uiStateProvider.notifier)
                              .toggleOutputPane();
                        }
                      },
                    ),
                    _MenuButton(
                      label: 'Phasor',
                      icon: Icons.multiline_chart_rounded,
                      onPressed: () {
                        _showFeatureDialog(
                          context,
                          title: 'Phasor Visualization',
                          icon: Icons.multiline_chart_rounded,
                          message:
                              'This feature will be live soon.\n\nInteractive phasor diagrams and visualization tools are currently under development.',
                        );
                      },
                    ),
                    _MenuButton(
                      label: 'LVRT',
                      icon: Icons.electric_bolt_rounded,
                      onPressed: () {
                        _showFeatureDialog(
                          context,
                          title: 'LVRT Analysis',
                          icon: Icons.electric_bolt_rounded,
                          message:
                              'This feature will be live soon.\n\nLow Voltage Ride Through (LVRT) analysis capabilities are currently under development.',
                        );
                      },
                    ),
                    _MenuButton(
                      label: 'Info',
                      icon: Icons.info_outline_rounded,
                      onPressed: () {
                        _showFeatureDialog(
                          context,
                          title: 'Vidyutik Urja Prabaha',
                          icon: Icons.info_outline_rounded,
                          message:
                              'Version 1.1.2\n\n'
                              'An Indigenous Application for Power System Analysis\n\n'
                              'For more details, visit:\n'
                              'www.pravahasim.co.in',
                        );
                      },
                    ),

                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Text(
                        'Components',
                        style: Theme.of(context)
                            .textTheme
                            .labelMedium
                            ?.copyWith(fontSize: 11, color: AppTheme.inverseOnSurfaceColor),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Text(
                        'Add Components',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.onSurfaceColor,
                            ),
                      ),
                    ),

                    // Component Buttons
                    _ComponentButton(
                      label: 'Generator',
                      onPressed: () {
                        _addComponent(ref, 'Generator', AppTheme.generatorColor);
                      },
                    ),
                    _ComponentButton(
                      label: 'BusBar',
                      onPressed: () {
                        _addComponent(ref, 'BusBar', AppTheme.busbarColor);
                      },
                    ),
                    _ComponentButton(
                      label: 'Transmission-Line',
                      onPressed: () {
                        _addComponent(
                            ref, 'Transmission-Line', AppTheme.transmissionLineColor);
                      },
                    ),
                    _ComponentButton(
                      label: 'Load',
                      onPressed: () {
                        _addComponent(ref, 'Load', AppTheme.loadColor);
                      },
                    ),
                    _ComponentButton(
                      label: 'Wind-Generator',
                      onPressed: () {
                        _addComponent(ref, 'Wind-Generator', AppTheme.windGeneratorColor);
                      },
                    ),
                    _ComponentButton(
                      label: 'Fault',
                      onPressed: () {
                        _addComponent(ref, 'Fault', AppTheme.faultColor);
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Close Button (always at bottom)
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DevelopersInfoPage(),
                      ),
                    );
                  },
                  child: const Text('Developers Info'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addComponent(
    WidgetRef ref,
    String type,
    Color color,
  ) {
    final appState = ref.read(appStateProvider);
    final newId = appState.globalComponentId + 1;
    final typeCounter = (appState.componentCounters[type] ?? 0) + 1;

    late PowerComponent component;
    final position = const Offset(150, 250);

    switch (type) {
      case 'Generator':
        component = Generator(
          id: newId,
          name: 'Generator $typeCounter',
          position: position,
        );
        break;
      case 'BusBar':
        component = BusBar(
          id: newId,
          name: 'BusBar $typeCounter',
          position: position,
        );
        break;
      case 'Transmission-Line':
        component = TransmissionLine(
          id: newId,
          name: 'Transmission-Line $typeCounter',
          position: position,
        );
        break;
      case 'Load':
        component = Load(
          id: newId,
          name: 'Load $typeCounter',
          position: position,
        );
        break;
      case 'Wind-Generator':
        component = WindGenerator(
          id: newId,
          name: 'Wind-Generator $typeCounter',
          position: position,
        );
        break;
      case 'Fault':
        component = Fault(
          id: newId,
          name: 'Fault $typeCounter',
          position: position,
        );
        break;
      default:
        return;
    }

    ref.read(appStateProvider.notifier).addComponent(component);
    ref
        .read(uiStateProvider.notifier)
        .updateStatus('Added ${component.displayName}');
  }

  void _showFeatureDialog(
    BuildContext context, {
    required String title,
    required String message,
    IconData icon = Icons.construction_rounded,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryColor
                        .withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 40,
                    color: AppTheme.secondaryColor,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                ),

                const SizedBox(height: 18),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryColor
                        .withOpacity(0.02),
                    borderRadius:
                        BorderRadius.circular(16),
                    border: Border.all(
                      color: AppTheme.secondaryColor
                          .withOpacity(0.25),
                    ),
                  ),
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(
                          color:
                              AppTheme.primaryColor,
                          height: 1.6,
                        ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _MenuButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 2.0),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: AppTheme.primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppTheme.primaryColor,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComponentButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _ComponentButton({
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onPressed,
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppTheme.inverseOnSurfaceColor,
                ),
          ),
        ),
      ),
    );
  }
}
