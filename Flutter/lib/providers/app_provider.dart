import 'package:flutter/material.dart';

class AppState {
  final bool isLeftDrawerOpen;
  final bool isRightPanelOpen;
  final bool isBottomSheetOpen;
  final String selectedScreen; // 'circuit', 'results', 'settings'

  const AppState({
    this.isLeftDrawerOpen = false,
    this.isRightPanelOpen = true,
    this.isBottomSheetOpen = false,
    this.selectedScreen = 'circuit',
  });

  AppState copyWith({
    bool? isLeftDrawerOpen,
    bool? isRightPanelOpen,
    bool? isBottomSheetOpen,
    String? selectedScreen,
  }) {
    return AppState(
      isLeftDrawerOpen: isLeftDrawerOpen ?? this.isLeftDrawerOpen,
      isRightPanelOpen: isRightPanelOpen ?? this.isRightPanelOpen,
      isBottomSheetOpen: isBottomSheetOpen ?? this.isBottomSheetOpen,
      selectedScreen: selectedScreen ?? this.selectedScreen,
    );
  }
}

class AppNotifier extends ChangeNotifier {
  AppState _state = const AppState();

  AppState get state => _state;

  bool get isLeftDrawerOpen => _state.isLeftDrawerOpen;
  bool get isRightPanelOpen => _state.isRightPanelOpen;
  bool get isBottomSheetOpen => _state.isBottomSheetOpen;
  String get selectedScreen => _state.selectedScreen;

  void toggleLeftDrawer() {
    _state = _state.copyWith(isLeftDrawerOpen: !_state.isLeftDrawerOpen);
    notifyListeners();
  }

  void closeLeftDrawer() {
    _state = _state.copyWith(isLeftDrawerOpen: false);
    notifyListeners();
  }

  void toggleRightPanel() {
    _state = _state.copyWith(isRightPanelOpen: !_state.isRightPanelOpen);
    notifyListeners();
  }

  void toggleBottomSheet() {
    _state = _state.copyWith(isBottomSheetOpen: !_state.isBottomSheetOpen);
    notifyListeners();
  }

  void selectScreen(String screen) {
    _state = _state.copyWith(selectedScreen: screen);
    notifyListeners();
  }
}
