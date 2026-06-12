import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/connection.dart';
import '../../domain/entities/power_component.dart';

class LayoutRepository {
  static const String layoutsKey = 'saved_layouts';

  Future<void> saveLayout({
    required String layoutName,
    required List<PowerComponent> components,
    required List<Connection> connections,
    required Map<String, int> componentCounters,
    required int globalComponentId,
  }) async {
    final prefs =
        await SharedPreferences.getInstance();

    final layoutData = {
      'name': layoutName,
      'timestamp': DateTime.now().toIso8601String(),
      'components':
          components.map((c) {
        return {
          'id': c.id,
          'name': c.name,
          'type': c.type,
          'x': c.position.dx,
          'y': c.position.dy,
          'params': c.params,
        };
      }).toList(),
      'connections':
          connections.map((c) {
        return {
          'id': c.id,
          'startComponentId':
              c.startComponentId,
          'endComponentId':
              c.endComponentId,
        };
      }).toList(),
      'componentCounters':
          componentCounters,
      'globalComponentId':
          globalComponentId,
    };

    await prefs.setString(
      'layout_$layoutName',
      jsonEncode(layoutData),
    );

    final layouts =
        prefs.getStringList(layoutsKey) ??
            [];

    if (!layouts.contains(layoutName)) {
      layouts.add(layoutName);

      await prefs.setStringList(
        layoutsKey,
        layouts,
      );
    }
  }

  Future<Map<String, String>>
      getSavedLayouts() async {
    final prefs =
        await SharedPreferences.getInstance();

    final layoutNames =
        prefs.getStringList(
              layoutsKey,
            ) ??
            [];

    final result =
        <String, String>{};

    for (final name
        in layoutNames) {
      final jsonString =
          prefs.getString(
        'layout_$name',
      );

      if (jsonString == null) {
        continue;
      }

      final data =
          jsonDecode(jsonString);

      result[name] =
          data['timestamp'] ??
              '';
    }

    return result;
  }

  Future<void> deleteLayout(
    String layoutName,
  ) async {
    final prefs =
        await SharedPreferences.getInstance();

    await prefs.remove(
      'layout_$layoutName',
    );

    final layouts =
        prefs.getStringList(layoutsKey) ??
            [];

    layouts.remove(layoutName);

    await prefs.setStringList(
      layoutsKey,
      layouts,
    );
  }

  Future<Map<String, dynamic>?>
      loadLayout(
    String layoutName,
  ) async {
    final prefs =
        await SharedPreferences.getInstance();

    final jsonString =
        prefs.getString(
      'layout_$layoutName',
    );

    if (jsonString == null) {
      return null;
    }

    final data =
        jsonDecode(jsonString);

    final components =
        <PowerComponent>[];

    for (final item
        in data['components']) {
      final position = Offset(
        (item['x'] as num).toDouble(),
        (item['y'] as num).toDouble(),
      );

      final params =
          Map<String, String>.from(
        item['params'] ?? {},
      );

      switch (item['type']) {
        case 'Generator':
          components.add(
            Generator(
              id: item['id'],
              name: item['name'],
              position: position,
              params: params,
            ),
          );
          break;

        case 'BusBar':
          components.add(
            BusBar(
              id: item['id'],
              name: item['name'],
              position: position,
              params: params,
            ),
          );
          break;

        case 'Transmission-Line':
          components.add(
            TransmissionLine(
              id: item['id'],
              name: item['name'],
              position: position,
              params: params,
            ),
          );
          break;

        case 'Load':
          components.add(
            Load(
              id: item['id'],
              name: item['name'],
              position: position,
              params: params,
            ),
          );
          break;

        case 'Wind-Generator':
          components.add(
            WindGenerator(
              id: item['id'],
              name: item['name'],
              position: position,
              params: params,
            ),
          );
          break;

        case 'Fault':
          components.add(
            Fault(
              id: item['id'],
              name: item['name'],
              position: position,
              params: params,
            ),
          );
          break;
      }
    }

    final connections =
        <Connection>[];

    for (final item
        in data['connections']) {
      connections.add(
        Connection(
          id: item['id'],
          startComponentId:
              item['startComponentId'],
          endComponentId:
              item['endComponentId'],
        ),
      );
    }

    return {
      'components': components,
      'connections': connections,
      'componentCounters':
          Map<String, int>.from(
        data['componentCounters'],
      ),
      'globalComponentId':
          data['globalComponentId'],
      'layoutName':
          data['name'],
      'timestamp': 
          data['timestamp'],
    };
  }
}