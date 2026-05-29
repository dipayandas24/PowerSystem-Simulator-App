import 'package:flutter/material.dart';

abstract class PowerComponent {
  final int id;
  final String name;
  final String type;
  final Offset position;
  final Map<String, String> params;

  PowerComponent({
    required this.id,
    required this.name,
    required this.type,
    required this.position,
    required this.params,
  });

  Color get displayColor;
  String get displayName => name;
  
  PowerComponent copyWith({
    int? id,
    String? name,
    String? type,
    Offset? position,
    Map<String, String>? params,
  });
}

class Generator extends PowerComponent {
  Generator({
    required int id,
    required String name,
    required Offset position,
    Map<String, String>? params,
  }) : super(
    id: id,
    name: name,
    type: 'Generator',
    position: position,
    params: params ?? {},
  );

  @override
  Color get displayColor => const Color(0xFFFF9999);

  @override
  Generator copyWith({
    int? id,
    String? name,
    String? type,
    Offset? position,
    Map<String, String>? params,
  }) {
    return Generator(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      params: params ?? this.params,
    );
  }
}

class BusBar extends PowerComponent {
  BusBar({
    required int id,
    required String name,
    required Offset position,
    Map<String, String>? params,
  }) : super(
    id: id,
    name: name,
    type: 'BusBar',
    position: position,
    params: params ?? {},
  );

  @override
  Color get displayColor => const Color(0xFF99CCFF);

  @override
  BusBar copyWith({
    int? id,
    String? name,
    String? type,
    Offset? position,
    Map<String, String>? params,
  }) {
    return BusBar(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      params: params ?? this.params,
    );
  }
}

class TransmissionLine extends PowerComponent {
  TransmissionLine({
    required int id,
    required String name,
    required Offset position,
    Map<String, String>? params,
  }) : super(
    id: id,
    name: name,
    type: 'Transmission-Line',
    position: position,
    params: params ?? {},
  );

  @override
  Color get displayColor => const Color(0xFFFFB366);

  @override
  TransmissionLine copyWith({
    int? id,
    String? name,
    String? type,
    Offset? position,
    Map<String, String>? params,
  }) {
    return TransmissionLine(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      params: params ?? this.params,
    );
  }
}

class Load extends PowerComponent {
  Load({
    required int id,
    required String name,
    required Offset position,
    Map<String, String>? params,
  }) : super(
    id: id,
    name: name,
    type: 'Load',
    position: position,
    params: params ?? {},
  );

  @override
  Color get displayColor => const Color(0xFF99FF99);

  @override
  Load copyWith({
    int? id,
    String? name,
    String? type,
    Offset? position,
    Map<String, String>? params,
  }) {
    return Load(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      params: params ?? this.params,
    );
  }
}

class WindGenerator extends PowerComponent {
  WindGenerator({
    required int id,
    required String name,
    required Offset position,
    Map<String, String>? params,
  }) : super(
    id: id,
    name: name,
    type: 'Wind-Generator',
    position: position,
    params: params ?? {},
  );

  @override
  Color get displayColor => const Color(0xFF99FFCC);

  @override
  WindGenerator copyWith({
    int? id,
    String? name,
    String? type,
    Offset? position,
    Map<String, String>? params,
  }) {
    return WindGenerator(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      params: params ?? this.params,
    );
  }
}

class Fault extends PowerComponent {
  Fault({
    required int id,
    required String name,
    required Offset position,
    Map<String, String>? params,
  }) : super(
    id: id,
    name: name,
    type: 'Fault',
    position: position,
    params: params ?? {},
  );

  @override
  Color get displayColor => const Color(0xFFFF99CC);

  @override
  Fault copyWith({
    int? id,
    String? name,
    String? type,
    Offset? position,
    Map<String, String>? params,
  }) {
    return Fault(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      params: params ?? this.params,
    );
  }
}
