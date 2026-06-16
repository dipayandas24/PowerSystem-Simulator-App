  import 'models/bus.dart';
  import 'models/branch.dart';
  import 'models/simulation_network.dart';

  import '../domain/entities/power_component.dart';
  import '../domain/entities/connection.dart';

  class CircuitHandler {
    final List<PowerComponent> components;
    final List<Connection> connections;

    CircuitHandler({
      required this.components,
      required this.connections,
    });

    double _getDouble(
      Map<String, String> params,
      String key,
      double fallback,
    ) {
      return double.tryParse(params[key] ?? '') ?? fallback;
    }

    /// Returns only BusBars
    List<BusBar> getBusBars() {
      return components
          .whereType<BusBar>()
          .toList();
    }

    /// Map BusBar component id -> Bus Number
    Map<int, int> buildBusMap() {
      final busBars = getBusBars();

      final map = <int, int>{};

      for (int i = 0; i < busBars.length; i++) {
        map[busBars[i].id] = i;
      }

      return map;
    }

    /// Build bus data exactly like old CircuitHandler.get_bus_data()
    List<Bus> extractBuses() {
      final busBars = getBusBars();

      final buses = <Bus>[];

      for (int i = 0; i < busBars.length; i++) {
        final busBar = busBars[i];

        bool isSlack = false;
        bool isPV = false;
        bool isPQ = true;

        double p = 0;
        double q = 0;

        double voltage = 1.0;
        double angle = 0.0;

        final connectedComponents =
            _findConnectedComponents(busBar.id);

        for (final component in connectedComponents) {
          // Generator
          if (component.type == 'Generator') {
            final slack =
                component.params['Slack Bus Generator'] ?? 'false';

            if (slack.toLowerCase() == 'true') {
              isSlack = true;
              isPV = false;
              isPQ = false;
            }

            p += _getDouble(
              component.params,
              'Active Power (p.u.)',
              1.0,
            );

            voltage = _getDouble(
              component.params,
              'Voltage Magnitude (p.u.)',
              1.0,
            );

            angle = _getDouble(
              component.params,
              'Phase Angle (degrees)',
              0.0,
            );
          }

          // Wind Generator
          if (component.type == 'Wind-Generator') {
            final mode =
                component.params['Mode Selection'] ?? 'PQ Mode';

            if (mode == 'PV Mode') {
              isPV = true;
              isPQ = false;
            }

            p += _getDouble(
              component.params,
              'Active Power (p.u.)',
              0.8,
            );

            q += _getDouble(
              component.params,
              'Reactive Power (p.u.)',
              0.1,
            );

            voltage = _getDouble(
              component.params,
              'Voltage Magnitude (p.u.)',
              1.0,
            );
          }

          // Load
          if (component.type == 'Load') {
            p -= _getDouble(
              component.params,
              'Active Power (p.u.)',
              0.5,
            );

            q -= _getDouble(
              component.params,
              'Reactive Power (p.u.)',
              0.2,
            );
          }
        }

        buses.add(
          Bus(
            id: i,
            name: busBar.displayName,
            voltage: voltage,
            angle: angle,
            p: p,
            q: q,
            isSlack: isSlack,
            isPV: isPV,
            isPQ: isPQ,
          ),
        );
      }

      return buses;
    }

    /// Extract transmission lines into branches
    List<Branch> extractBranches() {
      final busMap = buildBusMap();

      final branches = <Branch>[];

      for (final line in components.whereType<TransmissionLine>()) {
        final connected =
            _findConnectedBusBarsThroughLine(line.id);

        if (connected.length != 2) {
          continue;
        }

        final fromBus =
            busMap[connected.first.id];

        final toBus =
            busMap[connected.last.id];

        if (fromBus == null || toBus == null) {
          continue;
        }

        branches.add(
          Branch(
            fromBus: fromBus,
            toBus: toBus,
            resistance: _getDouble(
              line.params,
              'Resistance R (p.u.)',
              0.01,
            ),
            reactance: _getDouble(
              line.params,
              'Reactance X (p.u.)',
              0.05,
            ),
            admittance: _getDouble(
              line.params,
              'Charging Admittance (p.u.)',
              0.02,
            ),
          ),
        );
      }

      return branches;
    }
    
    bool _isConnectedToBusBar(PowerComponent component) {
      for (final conn in connections) {
        final otherId = conn.startComponentId == component.id
            ? conn.endComponentId
            : conn.endComponentId == component.id
                ? conn.startComponentId
                : null;

        if (otherId == null) continue;

        final matches =
            components.where((c) => c.id == otherId);

        if (matches.isNotEmpty && matches.first is BusBar) {
          return true;
        }
      }

      return false;
    }

    BusBar? _findConnectedBusBar(PowerComponent component) {
      for (final conn in connections) {
        final otherId = conn.startComponentId == component.id
            ? conn.endComponentId
            : conn.endComponentId == component.id
                ? conn.startComponentId
                : null;

        if (otherId == null) continue;

        final matches =
            components.where((c) => c.id == otherId);

        if (matches.isNotEmpty &&
            matches.first is BusBar) {
          return matches.first as BusBar;
        }
      }

      return null;
    }

    SimulationNetwork getBusData() {
      final busBars = getBusBars();

      final voltage =
          List<double>.filled(busBars.length, 1.0);

      final theta =
          List<double>.filled(busBars.length, 0.0);

      final activePower =
          List<double>.filled(busBars.length, 0.0);

      final reactivePower =
          List<double>.filled(busBars.length, 0.0);

      final slackBuses = <int>[];
      final pvBuses = <int>[];
      final pqBuses = <int>[];

      final busMap = buildBusMap();

      for (final component in components) {
        final busBar = _findConnectedBusBar(component);

        if (busBar == null) {
          continue;
        }

        final busIndex = busMap[busBar.id]!;

        if (component.type == 'Generator') {
          voltage[busIndex] = _getDouble(
            component.params,
            'Voltage Magnitude (p.u.)',
            1.0,
          );

          theta[busIndex] = _getDouble(
            component.params,
            'Phase Angle (degrees)',
            0.0,
          );

          activePower[busIndex] += _getDouble(
            component.params,
            'Active Power (p.u.)',
            1.0,
          );

          final slack =
              (component.params['Slack Bus Generator'] ?? 'false')
                  .toLowerCase() ==
              'true';

          if (slack) {
            if (!slackBuses.contains(busIndex + 1)) {
              slackBuses.add(busIndex + 1);
            }
          } else {
            if (!pvBuses.contains(busIndex + 1)) {
              pvBuses.add(busIndex + 1);
            }
          }
        }

        else if (component.type == 'Load') {
          activePower[busIndex] -= _getDouble(
            component.params,
            'Active Power (p.u.)',
            0.5,
          );

          reactivePower[busIndex] -= _getDouble(
            component.params,
            'Reactive Power (p.u.)',
            0.2,
          );
        }

        else if (component.type == 'Wind-Generator') {
          activePower[busIndex] += _getDouble(
            component.params,
            'Active Power (p.u.)',
            0.8,
          );

          final mode =
              component.params['Mode Selection'] ??
              'PQ Mode';

          if (mode == 'PV Mode') {
            voltage[busIndex] = _getDouble(
              component.params,
              'Voltage Magnitude (p.u.)',
              1.0,
            );

            if (!pvBuses.contains(busIndex + 1)) {
              pvBuses.add(busIndex + 1);
            }
          } else {
            reactivePower[busIndex] += _getDouble(
              component.params,
              'Reactive Power (p.u.)',
              0.1,
            );

            if (!pqBuses.contains(busIndex + 1)) {
              pqBuses.add(busIndex + 1);
            }
          }
        }
      }

      if (slackBuses.isEmpty && busBars.isNotEmpty) {
        slackBuses.add(1);

        pvBuses.remove(1);
        pqBuses.remove(1);
      }

      for (int bus = 1; bus <= busBars.length; bus++) {
        if (!slackBuses.contains(bus) &&
            !pvBuses.contains(bus) &&
            !pqBuses.contains(bus)) {
          pqBuses.add(bus);
        }
      }

      return SimulationNetwork(
        busCount: busBars.length,
        voltage: voltage,
        theta: theta,
        activePower: activePower,
        reactivePower: reactivePower,
        slackBuses: slackBuses,
        pvBuses: pvBuses,
        pqBuses: pqBuses,
      );
    }

    List<PowerComponent> _findConnectedComponents(
      int busBarId,
    ) {
      final result = <PowerComponent>[];

      for (final connection in connections) {
        int? otherId;

        if (connection.startComponentId == busBarId) {
          otherId = connection.endComponentId;
        } else if (connection.endComponentId == busBarId) {
          otherId = connection.startComponentId;
        }

        if (otherId == null) continue;

        final component = components
            .where((c) => c.id == otherId)
            .firstOrNull;

        if (component != null) {
          result.add(component);
        }
      }

      return result;
    }

    List<BusBar> _findConnectedBusBarsThroughLine(
      int lineId,
    ) {
      final buses = <BusBar>[];

      for (final connection in connections) {
        int? otherId;

        if (connection.startComponentId == lineId) {
          otherId = connection.endComponentId;
        } else if (connection.endComponentId == lineId) {
          otherId = connection.startComponentId;
        }

        if (otherId == null) continue;

        final component = components
            .where((c) => c.id == otherId)
            .firstOrNull;

        if (component is BusBar) {
          buses.add(component);
        }
      }

      return buses;
    }
  }