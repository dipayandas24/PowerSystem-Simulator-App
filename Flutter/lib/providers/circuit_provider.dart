import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/component.dart';
import '../models/connection.dart';
import '../models/circuit.dart';

class CircuitNotifier extends ChangeNotifier {
  Circuit _circuit = Circuit(
    id: const Uuid().v4(),
    name: 'New Circuit',
    components: [],
    connections: [],
  );

  String? _selectedComponentId;
  String? _connectionStartId;

  Circuit get circuit => _circuit;
  List<Component> get components => _circuit.components;
  List<Connection> get connections => _circuit.connections;
  String? get selectedComponentId => _selectedComponentId;
  String? get connectionStartId => _connectionStartId;

  int get componentCounter => _circuit.components.length;

  void createNewCircuit(String name) {
    _circuit = Circuit(
      id: const Uuid().v4(),
      name: name,
      components: [],
      connections: [],
    );
    _selectedComponentId = null;
    _connectionStartId = null;
    notifyListeners();
  }

  void addComponent(ComponentType type) {
    final component = Component(
      id: const Uuid().v4(),
      name: '${type.displayName} ${componentCounter + 1}',
      type: type,
      position: Offset2D(x: 200, y: 250),
    );

    _circuit = _circuit.copyWith(
      components: [..._circuit.components, component],
    );
    notifyListeners();
  }

  void updateComponent(Component component) {
    final index = _circuit.components.indexWhere((c) => c.id == component.id);
    if (index != -1) {
      final updated = [..._circuit.components];
      updated[index] = component;
      _circuit = _circuit.copyWith(components: updated);
      notifyListeners();
    }
  }

  void deleteComponent(String componentId) {
    // Remove component
    final updatedComponents = _circuit.components
        .where((c) => c.id != componentId)
        .toList();

    // Remove connections related to this component
    final updatedConnections = _circuit.connections
        .where((conn) =>
            conn.startComponentId != componentId &&
            conn.endComponentId != componentId)
        .toList();

    _circuit = _circuit.copyWith(
      components: updatedComponents,
      connections: updatedConnections,
    );

    if (_selectedComponentId == componentId) {
      _selectedComponentId = null;
    }

    notifyListeners();
  }

  void selectComponent(String? componentId) {
    _selectedComponentId = componentId;
    notifyListeners();
  }

  void startConnection(String componentId) {
    _connectionStartId = componentId;
    notifyListeners();
  }

  void endConnection(String endComponentId) {
    if (_connectionStartId != null && _connectionStartId != endComponentId) {
      // Check if connection already exists
      if (!_circuit.hasConnection(_connectionStartId!, endComponentId)) {
        final connection = Connection(
          id: const Uuid().v4(),
          startComponentId: _connectionStartId!,
          endComponentId: endComponentId,
        );

        _circuit = _circuit.copyWith(
          connections: [..._circuit.connections, connection],
        );
      }
    }
    _connectionStartId = null;
    notifyListeners();
  }

  void cancelConnection() {
    _connectionStartId = null;
    notifyListeners();
  }

  void deleteConnection(String connectionId) {
    final updated = _circuit.connections
        .where((c) => c.id != connectionId)
        .toList();
    _circuit = _circuit.copyWith(connections: updated);
    notifyListeners();
  }

  Component? getComponent(String id) {
    try {
      return _circuit.components.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  Connection? getConnection(String id) {
    try {
      return _circuit.connections.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }
}
