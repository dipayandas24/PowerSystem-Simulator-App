import '../domain/entities/power_component.dart';
import '../domain/entities/connection.dart';
import 'contingency_result.dart';

import 'circuit_handler.dart';
import 'ybus_builder.dart';
import 'newton_raphson.dart';

class ContingencyAnalyzer {
  static Set<int> findDisconnectedComponents({
    required List<PowerComponent> components,
    required List<Connection> connections,
  }) {
    if (components.isEmpty) {
      return {};
    }

    final adjacency = <int, Set<int>>{};

    for (final component in components) {
      adjacency[component.id] = {};
    }

    for (final connection in connections) {
      adjacency[connection.startComponentId]
          ?.add(connection.endComponentId);

      adjacency[connection.endComponentId]
          ?.add(connection.startComponentId);
    }

    final visited = <int>{};

    final startId = components.first.id;

    final queue = <int>[startId];

    visited.add(startId);

    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);

      for (final neighbor in adjacency[current] ?? {}) {
        if (!visited.contains(neighbor)) {
          visited.add(neighbor);
          queue.add(neighbor);
        }
      }
    }

    final allIds =
        components.map((c) => c.id).toSet();

    return allIds.difference(visited);
  }

  static List<String> getDisconnectedNames({
    required List<PowerComponent> components,
    required Set<int> disconnectedIds,
  }) {
    return components
        .where(
          (component) =>
              disconnectedIds.contains(
            component.id,
          ),
        )
        .map(
          (component) =>
              component.displayName,
        )
        .toList();
  }

  static ({
    List<PowerComponent> components,
    List<Connection> connections,
  })
  createOutageCase({
    required int outagedComponentId,
    required List<PowerComponent> components,
    required List<Connection> connections,
  }) {
    final remainingComponents =
        components.where(
      (component) =>
          component.id !=
          outagedComponentId,
    ).toList();

    final remainingConnections =
        connections.where(
      (connection) =>
          connection.startComponentId !=
              outagedComponentId &&
          connection.endComponentId !=
              outagedComponentId,
    ).toList();

    return (
      components: remainingComponents,
      connections: remainingConnections,
    );
  }

  static ContingencyResult analyze({
    required PowerComponent outagedComponent,
    required List<PowerComponent> components,
    required List<Connection> connections,
  }) {
    final outageCase =
        createOutageCase(
      outagedComponentId:
          outagedComponent.id,
      components: components,
      connections: connections,
    );

    final disconnectedIds =
        findDisconnectedComponents(
      components:
          outageCase.components,
      connections:
          outageCase.connections,
    );

    final disconnectedNames =
        getDisconnectedNames(
      components:
          outageCase.components,
      disconnectedIds:
          disconnectedIds,
    );

    final connectedComponents =
        outageCase.components
            .where(
              (component) =>
                  !disconnectedIds.contains(
                component.id,
              ),
            )
            .toList();

    final connectedConnections =
        outageCase.connections
            .where(
              (connection) =>
                  !disconnectedIds.contains(
                      connection.startComponentId) &&
                  !disconnectedIds.contains(
                      connection.endComponentId),
            )
            .toList();

    final circuit = CircuitHandler(
      components: connectedComponents,
      connections: connectedConnections,
    );

    final buses =
        circuit.extractBuses();

    final branches =
        circuit.extractBranches();

    final network =
        circuit.getBusData(); 

    final yBus = YBusBuilder(
      buses: buses,
      branches: branches,
    ).build();           

    if (buses.length < 2) {
      return ContingencyResult(
        converged: false,
        outagedComponent:
            outagedComponent.displayName,
        disconnectedComponents:
            disconnectedNames,
        voltages: const [],
        angles: const [],
        pLoss: 0,
        qLoss: 0,
        maxVoltageDeviation: 0,
        errorMessage:
            'Insufficient buses remaining after outage.',
      );
    }    

    // print('===== CONTINGENCY DEBUG =====');
    // print('Connected Components: ${connectedComponents.length}');
    // print('Connected Connections: ${connectedConnections.length}');
    // print('Buses: ${buses.length}');
    // print('Branches: ${branches.length}');
    // print('Slack Buses: ${network.slackBuses}');
    // print('PV Buses: ${network.pvBuses}');
    // print('PQ Buses: ${network.pqBuses}');
    // print('Running NR...');

    final lfResult = NewtonRaphson.solve(
      yBus: yBus,
      network: network,
    );

    // print('NR Finished');
    // print('Converged: ${lfResult.converged}');
    // print('Voltages: ${lfResult.voltage}');

    double maxVoltageDeviation = 0;

    for (final v in lfResult.voltage) {
      final deviation = (1.0 - v).abs();

      if (deviation > maxVoltageDeviation) {
        maxVoltageDeviation = deviation;
      }
    }

    return ContingencyResult(
      converged: lfResult.converged,
      outagedComponent:
          outagedComponent.displayName,
      disconnectedComponents:
          disconnectedNames,
      voltages: lfResult.voltage,
      angles: lfResult.angle,
      pLoss: lfResult.pLoss,
      qLoss: lfResult.qLoss,
      maxVoltageDeviation:
          maxVoltageDeviation,
      errorMessage: null,
    );
  }
}