import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/power_component.dart';

class UIState {
  final bool leftDrawerOpen;
  final bool rightDrawerOpen;
  final bool outputPaneOpen;
  final bool connectingMode;
  final PowerComponent? startBlock;
  final PowerComponent? selectedComponent;
  final Offset? contextCardPosition;
  final String statusMessage;

  const UIState({
    required this.leftDrawerOpen,
    required this.rightDrawerOpen,
    required this.outputPaneOpen,
    required this.connectingMode,
    required this.startBlock,
    required this.selectedComponent,
    required this.contextCardPosition,
    required this.statusMessage,
  });

  UIState copyWith({
    bool? leftDrawerOpen,
    bool? rightDrawerOpen,
    bool? outputPaneOpen,
    bool? connectingMode,
    PowerComponent? startBlock,
    PowerComponent? selectedComponent,
    Offset? contextCardPosition,
    String? statusMessage,
  }) {
    return UIState(
      leftDrawerOpen: leftDrawerOpen ?? this.leftDrawerOpen,
      rightDrawerOpen: rightDrawerOpen ?? this.rightDrawerOpen,
      outputPaneOpen: outputPaneOpen ?? this.outputPaneOpen,
      connectingMode: connectingMode ?? this.connectingMode,
      startBlock: startBlock ?? this.startBlock,
      selectedComponent: selectedComponent ?? this.selectedComponent,
      contextCardPosition: contextCardPosition ?? this.contextCardPosition,
      statusMessage: statusMessage ?? this.statusMessage,
    );
  }
}

class UIStateNotifier extends StateNotifier<UIState> {
  UIStateNotifier()
      : super(
          const UIState(
            leftDrawerOpen: false,
            rightDrawerOpen: false,
            outputPaneOpen: false,
            connectingMode: false,
            startBlock: null,
            selectedComponent: null,
            contextCardPosition: null,
            statusMessage: 'Status: Ready',
          ),
        );

  void toggleLeftDrawer() {
    state = state.copyWith(leftDrawerOpen: !state.leftDrawerOpen);
  }

  void toggleRightDrawer() {
    state = state.copyWith(rightDrawerOpen: !state.rightDrawerOpen);
  }

  void toggleOutputPane() {
    state = state.copyWith(outputPaneOpen: !state.outputPaneOpen);
  }

  void startConnection(PowerComponent component) {
    state = state.copyWith(
      connectingMode: true,
      startBlock: component,
      statusMessage: 'Starting connection from ${component.displayName}',
    );
  }

  void endConnection() {
    state = state.copyWith(
      connectingMode: false,
      startBlock: null,
    );
  }

  void selectComponent(PowerComponent component) {
    state = state.copyWith(selectedComponent: component);
  }

  void deselectComponent() {
    state = state.copyWith(selectedComponent: null);
  }

  void showContextCard(PowerComponent component, Offset position) {
    state = state.copyWith(
      selectedComponent: component,
      contextCardPosition: position,
    );
  }

  void hideContextCard() {
    state = state.copyWith(
      selectedComponent: null,
      contextCardPosition: null,
    );
  }

  void updateStatus(String message) {
    state = state.copyWith(statusMessage: message);
  }

  void reset() {
    state = const UIState(
      leftDrawerOpen: false,
      rightDrawerOpen: false,
      outputPaneOpen: false,
      connectingMode: false,
      startBlock: null,
      selectedComponent: null,
      contextCardPosition: null,
      statusMessage: 'Status: Ready',
    );
  }
}

final uiStateProvider = StateNotifierProvider<UIStateNotifier, UIState>((ref) {
  return UIStateNotifier();
});
