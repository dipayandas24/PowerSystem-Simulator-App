import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/power_component.dart';
import '../../domain/entities/connection.dart';

class AppState {
  final List<PowerComponent> components;
  final List<Connection> connections;
  final double zoomLevel;
  final Offset panOffset;
  final Map<String, int> componentCounters;
  final int globalComponentId;

  const AppState({
    required this.components,
    required this.connections,
    required this.zoomLevel,
    required this.panOffset,
    required this.componentCounters,
    required this.globalComponentId,
  });

  AppState copyWith({
    List<PowerComponent>? components,
    List<Connection>? connections,
    double? zoomLevel,
    Offset? panOffset,
    Map<String, int>? componentCounters,
    int? globalComponentId,
  }) {
    return AppState(
      components: components ?? this.components,
      connections: connections ?? this.connections,
      zoomLevel: zoomLevel ?? this.zoomLevel,
      panOffset: panOffset ?? this.panOffset,
      componentCounters: componentCounters ?? this.componentCounters,
      globalComponentId: globalComponentId ?? this.globalComponentId,
    );
  }
}

class AppStateNotifier extends StateNotifier<AppState> {
  AppStateNotifier()
      : super(
          const AppState(
            components: [],
            connections: [],
            zoomLevel: 1.0,
            panOffset: Offset.zero,
            globalComponentId: 0,
            componentCounters: {
              'Generator': 0,
              'BusBar': 0,
              'Transmission-Line': 0,
              'Load': 0,
              'Transformer': 0,
              'Wind-Generator': 0,
              'Solar-PV-Module': 0,
              'Fault': 0,
            },
          ),
        );
  
  void loadLayout({
    required List<PowerComponent> components,
    required List<Connection> connections,
    required Map<String, int> componentCounters,
    required int globalComponentId,
  }) {
    state = state.copyWith(
      components: components,
      connections: connections,
      componentCounters: componentCounters,
      globalComponentId: globalComponentId,
    );
  }

  void addComponent(PowerComponent component) {
    final newCounters = Map<String, int>.from(state.componentCounters);
    newCounters[component.type] = (newCounters[component.type] ?? 0) + 1;

    state = state.copyWith(
      components: [...state.components, component],
      componentCounters: newCounters,
      globalComponentId: state.globalComponentId + 1,
    );
  }

  void removeComponent(PowerComponent component) {
    state = state.copyWith(
      components: state.components
          .where((c) => c.id != component.id || c.type != component.type)
          .toList(),
      connections: state.connections
          .where((conn) =>
              conn.startComponentId != component.id &&
              conn.endComponentId != component.id)
          .toList(),
    );
  }

  void removeComponentById(int id) {
    state = state.copyWith(
      components: state.components
          .where((c) => c.id != id)
          .toList(),
      connections: state.connections
          .where((conn) =>
              conn.startComponentId != id &&
              conn.endComponentId != id)
          .toList(),
    );
  }

  void updateComponentParams(int id, Map<String, dynamic> params) {
    final updated = state.components.map((c) {
      if (c.id == id) {
        // Merge new params with existing ones
        final mergedParams = {...c.params};
        params.forEach((k, v) {
          mergedParams[k] = v.toString();
        });
        return c.copyWith(params: mergedParams);
      }
      return c;
    }).toList();

    state = state.copyWith(components: updated);
  }

  void updateComponent(PowerComponent component) {
    final updated = state.components.map((c) {
      if (c.id == component.id && c.type == component.type) {
        return component;
      }
      return c;
    }).toList();

    state = state.copyWith(components: updated);
  }

  void addConnection(Connection connection) {
    state = state.copyWith(
      connections: [...state.connections, connection],
    );
  }

  void removeConnection(Connection connection) {
    state = state.copyWith(
      connections: state.connections
          .where((c) => c.id != connection.id)
          .toList(),
    );
  }

  void setZoomLevel(double zoom) {
    state = state.copyWith(zoomLevel: zoom);
  }

  void setPanOffset(Offset offset) {
    state = state.copyWith(panOffset: offset);
  }

  void clearAll() {
    state = state.copyWith(
      components: [],
      connections: [],
      zoomLevel: 1.0,
      panOffset: Offset.zero,
      globalComponentId: 0,
    );
  }
}

final appStateProvider =
    StateNotifierProvider<AppStateNotifier, AppState>((ref) {
  return AppStateNotifier();
});
