import '../../domain/entities/connection.dart';
import '../../domain/entities/power_component.dart';

class SavedLayout {
  final String name;
  final List<PowerComponent> components;
  final List<Connection> connections;
  final Map<String, int> componentCounters;
  final int globalComponentId;

  const SavedLayout({
    required this.name,
    required this.components,
    required this.connections,
    required this.componentCounters,
    required this.globalComponentId,
  });
}