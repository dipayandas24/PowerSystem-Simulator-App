import 'package:flutter_riverpod/flutter_riverpod.dart';

class FaultAnalysisState {
  final String selectedFaultBus;
  final double faultImpedance;
  final List<String> outputMessages;
  final bool isAnalyzing;
  final String? errorMessage;
  const FaultAnalysisState({
    required this.selectedFaultBus,
    required this.faultImpedance,
    required this.outputMessages,
    required this.isAnalyzing,
    required this.errorMessage,
  });
  FaultAnalysisState copyWith({
    String? selectedFaultBus,
    double? faultImpedance,
    List<String>? outputMessages,
    bool? isAnalyzing,
    String? errorMessage,
  }) {
    return FaultAnalysisState(
      selectedFaultBus: selectedFaultBus ?? this.selectedFaultBus,
      faultImpedance: faultImpedance ?? this.faultImpedance,
      outputMessages: outputMessages ?? this.outputMessages,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class FaultAnalysisNotifier extends StateNotifier<FaultAnalysisState> {
  FaultAnalysisNotifier()
      : super(
          const FaultAnalysisState(
            selectedFaultBus: 'Bus 1',
            faultImpedance: 0.0,
            outputMessages: [],
            isAnalyzing: false,
            errorMessage: null,
          ),
        );
  void setFaultBus(String bus) {
    state = state.copyWith(selectedFaultBus: bus);
  }

  void setFaultImpedance(double impedance) {
    state = state.copyWith(faultImpedance: impedance);
  }

  void setAnalyzing(bool isAnalyzing) {
    state = state.copyWith(isAnalyzing: isAnalyzing);
  }

  void addOutput(List<String> messages) {
    final updated = [...state.outputMessages, ...messages];
    state = state.copyWith(outputMessages: updated);
  }

  void clearOutput() {
    state = state.copyWith(outputMessages: []);
  }

  void setError(String error) {
    state = state.copyWith(errorMessage: error);
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

final faultAnalysisProvider =
    StateNotifierProvider<FaultAnalysisNotifier, FaultAnalysisState>(
  (ref) => FaultAnalysisNotifier(),
);
