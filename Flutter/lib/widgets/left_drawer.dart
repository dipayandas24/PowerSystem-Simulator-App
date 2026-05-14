import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/component.dart';
import '../providers/circuit_provider.dart';
import '../providers/app_provider.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      color: const Color(0xFF444444),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            color: const Color(0xFF333333),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Menu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Provider.of<AppNotifier>(context, listen: false)
                        .closeLeftDrawer();
                  },
                  child: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
          ),

          // Menu Buttons
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _MenuButton(
                  icon: Icons.save,
                  label: 'Save Layout',
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                _MenuButton(
                  icon: Icons.folder_open,
                  label: 'Load Layout',
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                _MenuButton(
                  icon: Icons.play_arrow,
                  label: 'Simulate',
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                _MenuButton(
                  icon: Icons.flash_on,
                  label: 'Fault Analysis',
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                _MenuButton(
                  icon: Icons.info,
                  label: 'Info',
                  onTap: () {},
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Components Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(color: Colors.grey),
                const SizedBox(height: 8),
                const Text(
                  'Components',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Click to add components...',
                  style: TextStyle(color: Color(0xFFCCCCCC), fontSize: 11),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Component Buttons
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final componentType in ComponentType.values)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _ComponentButton(
                          label: componentType.displayName,
                          color: componentType.color,
                          onTap: () {
                            Provider.of<CircuitNotifier>(context, listen: false)
                                .addComponent(componentType);
                            Provider.of<AppNotifier>(context, listen: false)
                                .closeLeftDrawer();
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF555555),
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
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
  final Color color;
  final VoidCallback onTap;

  const _ComponentButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
