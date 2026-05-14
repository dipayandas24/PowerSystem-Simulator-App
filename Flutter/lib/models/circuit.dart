import 'component.dart';
import 'connection.dart';

class Circuit {
  final String id;
  final String name;
  final List<Component> components;
  final List<Connection> connections;
  final DateTime createdAt;
  final DateTime updatedAt;

  Circuit({
    required this.id,
    required this.name,
    this.components = const [],
    this.connections = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Circuit.fromJson(Map<String, dynamic> json)
      : id = json['id'] as String,
        name = json['name'] as String,
        components = (json['components'] as List<dynamic>?)
                ?.map((e) => Component.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        connections = (json['connections'] as List<dynamic>?)
                ?.map((e) => Connection.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        createdAt = DateTime.parse(json['createdAt'] as String? ?? DateTime.now().toIso8601String()),
        updatedAt = DateTime.parse(json['updatedAt'] as String? ?? DateTime.now().toIso8601String());

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'components': components.map((e) => e.toJson()).toList(),
        'connections': connections.map((e) => e.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  Circuit copyWith({
    String? id,
    String? name,
    List<Component>? components,
    List<Connection>? connections,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Circuit(
      id: id ?? this.id,
      name: name ?? this.name,
      components: components ?? this.components,
      connections: connections ?? this.connections,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Component? getComponentById(String componentId) {
    try {
      return components.firstWhere((c) => c.id == componentId);
    } catch (e) {
      return null;
    }
  }

  bool hasConnection(String startId, String endId) {
    return connections.any(
      (c) => (c.startComponentId == startId && c.endComponentId == endId) ||
          (c.startComponentId == endId && c.endComponentId == startId),
    );
  }
}
