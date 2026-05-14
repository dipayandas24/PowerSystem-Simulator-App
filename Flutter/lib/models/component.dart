import 'package:flutter/material.dart';

enum ComponentType {
  generator('Generator', Color.fromARGB(255, 76, 175, 80)),
  busbar('BusBar', Color.fromARGB(255, 33, 150, 243)),
  load('Load', Color.fromARGB(255, 255, 152, 0)),
  transmissionLine('Transmission-Line', Color.fromARGB(255, 156, 39, 176)),
  transformer('Transformer', Color.fromARGB(255, 244, 67, 54)),
  windGenerator('Wind-Generator', Color.fromARGB(255, 0, 188, 212)),
  solarPv('Solar-PV', Color.fromARGB(255, 255, 193, 7));

  final String displayName;
  final Color color;

  const ComponentType(this.displayName, this.color);

  static ComponentType fromString(String value) {
    return ComponentType.values.firstWhere(
      (e) => e.displayName == value,
      orElse: () => ComponentType.busbar,
    );
  }
}

class Offset2D {
  final double x;
  final double y;

  Offset2D({required this.x, required this.y});

  Offset2D.fromJson(Map<String, dynamic> json)
      : x = (json['x'] as num).toDouble(),
        y = (json['y'] as num).toDouble();

  Map<String, dynamic> toJson() => {'x': x, 'y': y};

  Offset2D copyWith({double? x, double? y}) {
    return Offset2D(
      x: x ?? this.x,
      y: y ?? this.y,
    );
  }

  Offset toOffset() => Offset(x, y);
}

class Component {
  final String id;
  final String name;
  final ComponentType type;
  final Offset2D position;
  final double width;
  final double height;
  final Map<String, dynamic> properties;

  Component({
    required this.id,
    required this.name,
    required this.type,
    required this.position,
    this.width = 60,
    this.height = 40,
    Map<String, dynamic>? properties,
  }) : properties = properties ?? {};

  Component.fromJson(Map<String, dynamic> json)
      : id = json['id'] as String,
        name = json['name'] as String,
        type = ComponentType.fromString(json['type'] as String),
        position = Offset2D.fromJson(json['position'] as Map<String, dynamic>),
        width = (json['width'] as num?)?.toDouble() ?? 60,
        height = (json['height'] as num?)?.toDouble() ?? 40,
        properties = (json['properties'] as Map<String, dynamic>?) ?? {};

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.displayName,
        'position': position.toJson(),
        'width': width,
        'height': height,
        'properties': properties,
      };

  Component copyWith({
    String? id,
    String? name,
    ComponentType? type,
    Offset2D? position,
    double? width,
    double? height,
    Map<String, dynamic>? properties,
  }) {
    return Component(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      position: position ?? this.position,
      width: width ?? this.width,
      height: height ?? this.height,
      properties: properties ?? this.properties,
    );
  }

  // Get component size based on type
  static Map<ComponentType, Size> getSizes() {
    return {
      ComponentType.generator: const Size(140, 140),
      ComponentType.busbar: const Size(150, 80),
      ComponentType.load: const Size(110, 110),
      ComponentType.transmissionLine: const Size(110, 110),
      ComponentType.transformer: const Size(120, 120),
      ComponentType.windGenerator: const Size(140, 140),
      ComponentType.solarPv: const Size(120, 120),
    };
  }

  Size getSize() {
    return getSizes()[type] ?? const Size(120, 120);
  }
}
