import 'package:flutter_riverpod/flutter_riverpod.dart';

class OutputNotifier extends StateNotifier<List<String>> {
  OutputNotifier() : super([]);

  void add(String message) {
    state = [...state, message];
  }

  void addAll(List<String> messages) {
    state = [...state, ...messages];
  }

  void clear() {
    state = [];
  }
}

final outputProvider =
    StateNotifierProvider<OutputNotifier, List<String>>(
  (ref) => OutputNotifier(),
);