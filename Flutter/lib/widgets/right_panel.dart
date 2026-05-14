import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/circuit_provider.dart';

class RightPanel extends StatelessWidget {
  const RightPanel({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      color: const Color(0xFF555555),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            color: const Color(0xFF333333),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: const Text(
              'Properties',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Content
          Expanded(
            child: Consumer<CircuitNotifier>(
              builder: (context, circuitNotifier, _) {
                final selectedId = circuitNotifier.selectedComponentId;

                if (selectedId == null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        'Select a component to view properties',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                }

                final component = circuitNotifier.getComponent(selectedId);

                if (component == null) {
                  return const SizedBox();
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Component info
                      _PropertyField(
                        label: 'Name',
                        value: component.name,
                      ),
                      const SizedBox(height: 12),
                      _PropertyField(
                        label: 'Type',
                        value: component.type.displayName,
                      ),
                      const SizedBox(height: 12),
                      _PropertyField(
                        label: 'Position X',
                        value: component.position.x.toStringAsFixed(2),
                      ),
                      const SizedBox(height: 12),
                      _PropertyField(
                        label: 'Position Y',
                        value: component.position.y.toStringAsFixed(2),
                      ),
                      const SizedBox(height: 12),
                      _PropertyField(
                        label: 'Width',
                        value: component.width.toStringAsFixed(2),
                      ),
                      const SizedBox(height: 12),
                      _PropertyField(
                        label: 'Height',
                        value: component.height.toStringAsFixed(2),
                      ),
                      const SizedBox(height: 16),

                      // Delete button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            circuitNotifier.deleteComponent(component.id);
                          },
                          icon: const Icon(Icons.delete),
                          label: const Text('Delete'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PropertyField extends StatelessWidget {
  final String label;
  final String value;

  const _PropertyField({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF666666),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}
