import 'package:flutter_riverpod/flutter_riverpod.dart';

class SimulationState {
  final String selectedLFMethod;
  final String selectedFaultType;
  final List<String> outputMessages;
  final bool isSimulating;
  final String? errorMessage;

  const SimulationState({
    required this.selectedLFMethod,
    required this.selectedFaultType,
    required this.outputMessages,
    required this.isSimulating,
    required this.errorMessage,
  });

  SimulationState copyWith({
    String? selectedLFMethod,
    String? selectedFaultType,
    List<String>? outputMessages,
    bool? isSimulating,
    String? errorMessage,
  }) {
    return SimulationState(
      selectedLFMethod: selectedLFMethod ?? this.selectedLFMethod,
      selectedFaultType: selectedFaultType ?? this.selectedFaultType,
      outputMessages: outputMessages ?? this.outputMessages,
      isSimulating: isSimulating ?? this.isSimulating,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class SimulationNotifier extends StateNotifier<SimulationState> {
  SimulationNotifier()
      : super(
          const SimulationState(
            selectedLFMethod: 'Newton-Raphson LF',
            selectedFaultType: 'S.Fault - LLL',
            outputMessages: [],
            isSimulating: false,
            errorMessage: null,
          ),
        );

  void setLFMethod(String method) {
    state = state.copyWith(selectedLFMethod: method);
  }

  void setFaultType(String faultType) {
    state = state.copyWith(selectedFaultType: faultType);
  }

  void addOutput(String message) {
    state = state.copyWith(
      outputMessages: [...state.outputMessages, message],
    );
  }

  void clearOutput() {
    state = state.copyWith(outputMessages: []);
  }

  void setSimulating(bool value) {
    state = state.copyWith(isSimulating: value);
  }

  void setError(String? error) {
    state = state.copyWith(errorMessage: error);
  }
}

final simulationProvider =
    StateNotifierProvider<SimulationNotifier, SimulationState>((ref) {
  return SimulationNotifier();
});
