import '../domain/entities/power_component.dart';
import '../domain/entities/connection.dart';

class ValidationResult {
  final bool isValid;
  final List<String> messages;

  const ValidationResult({
    required this.isValid,
    required this.messages,
  });
}

class NetworkValidator {
  static ValidationResult validate({
    required List<PowerComponent> components,
    required List<Connection> connections,
  }) {
    final messages = <String>[];

    final generators = components
        .where((c) => c.type == 'Generator')
        .toList();

    final busBars = components
        .where((c) => c.type == 'BusBar')
        .toList();

    final loads = components
        .where((c) => c.type == 'Load')
        .toList();

    final transmissionLines = components
        .where((c) => c.type == 'Transmission-Line')
        .toList();

    //
    // No BusBar
    //
    if (busBars.isEmpty) {
      messages.add(
          'ERROR: No BusBar found in the network.');
      messages.add(
          'Load Flow requires at least one BusBar.');
      return ValidationResult(
        isValid: false,
        messages: messages,
      );
    }

    //
    // No Generator
    //
    if (generators.isEmpty) {
      messages.add(
          'ERROR: No Generator found.');
      messages.add(
          'At least one Generator is required.');
      return ValidationResult(
        isValid: false,
        messages: messages,
      );
    }

    //
    // Slack Bus Check
    //
    int slackCount = 0;

    for (final generator in generators) {
      final slack =
          generator.params['Slack Bus Generator']
                  ?.toLowerCase() ==
              'true';

      if (slack) {
        slackCount++;
      }
    }

    if (slackCount == 0) {
      messages.add(
          'ERROR: No Slack Bus Generator found.');
      messages.add(
          'Newton-Raphson requires exactly one Slack Bus.');
      messages.add(
          'Enable "Slack Bus Generator" in Generator parameters.');
      return ValidationResult(
        isValid: false,
        messages: messages,
      );
    }

    if (slackCount > 1) {
      messages.add(
          'ERROR: Multiple Slack Bus Generators detected.');
      messages.add(
          'Only one Slack Bus is allowed.');
      return ValidationResult(
        isValid: false,
        messages: messages,
      );
    }

    //
    // Generator Connection Check
    //
    for (final generator in generators) {
      final connected = connections.any(
        (c) =>
            c.startComponentId == generator.id ||
            c.endComponentId == generator.id,
      );

      if (!connected) {
        messages.add(
            'ERROR: ${generator.displayName} is not connected.');
        return ValidationResult(
          isValid: false,
          messages: messages,
        );
      }
    }

    //
    // Load Connection Check
    //
    for (final load in loads) {
      final connected = connections.any(
        (c) =>
            c.startComponentId == load.id ||
            c.endComponentId == load.id,
      );

      if (!connected) {
        messages.add(
            'ERROR: ${load.displayName} is not connected.');
        return ValidationResult(
          isValid: false,
          messages: messages,
        );
      }
    }

    //
    // Transmission Line Check
    //
    for (final line in transmissionLines) {
      int count = 0;

      for (final connection in connections) {
        if (connection.startComponentId ==
                line.id ||
            connection.endComponentId ==
                line.id) {
          count++;
        }
      }

      if (count < 2) {
        messages.add(
            'ERROR: ${line.displayName} is incomplete.');
        messages.add(
            'Each transmission line must connect two BusBars.');
        return ValidationResult(
          isValid: false,
          messages: messages,
        );
      }
    }

    //
    // Warning: No Load
    //
    if (loads.isEmpty) {
      messages.add(
          'WARNING: No Load connected.');
      messages.add(
          'Results may be trivial.');
    }

    messages.insert(
      0,
      'Network validation passed.',
    );

    return ValidationResult(
      isValid: true,
      messages: messages,
    );
  }
}