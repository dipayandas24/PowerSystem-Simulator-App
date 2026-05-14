import 'package:flutter/material.dart';

class ZoomPanState {
  final double zoomLevel;
  final Offset panOffset;
  final double minZoom;
  final double maxZoom;

  const ZoomPanState({
    this.zoomLevel = 1.0,
    this.panOffset = const Offset(0, 0),
    this.minZoom = 0.5,
    this.maxZoom = 3.0,
  });

  ZoomPanState copyWith({
    double? zoomLevel,
    Offset? panOffset,
    double? minZoom,
    double? maxZoom,
  }) {
    return ZoomPanState(
      zoomLevel: zoomLevel ?? this.zoomLevel,
      panOffset: panOffset ?? this.panOffset,
      minZoom: minZoom ?? this.minZoom,
      maxZoom: maxZoom ?? this.maxZoom,
    );
  }

  ZoomPanState zoomIn({double increment = 0.1}) {
    final newZoom = (zoomLevel + increment).clamp(minZoom, maxZoom);
    return copyWith(zoomLevel: newZoom);
  }

  ZoomPanState zoomOut({double decrement = 0.1}) {
    final newZoom = (zoomLevel - decrement).clamp(minZoom, maxZoom);
    return copyWith(zoomLevel: newZoom);
  }

  ZoomPanState resetZoom() {
    return copyWith(zoomLevel: 1.0, panOffset: Offset.zero);
  }

  ZoomPanState pan(Offset delta) {
    return copyWith(
      panOffset: panOffset + delta,
    );
  }
}

class ZoomPanNotifier extends ChangeNotifier {
  ZoomPanState _state = const ZoomPanState();

  ZoomPanState get state => _state;

  double get zoomLevel => _state.zoomLevel;
  Offset get panOffset => _state.panOffset;

  void zoomIn({double increment = 0.1}) {
    _state = _state.zoomIn(increment: increment);
    notifyListeners();
  }

  void zoomOut({double decrement = 0.1}) {
    _state = _state.zoomOut(decrement: decrement);
    notifyListeners();
  }

  void resetZoom() {
    _state = _state.resetZoom();
    notifyListeners();
  }

  void pan(Offset delta) {
    _state = _state.pan(delta);
    notifyListeners();
  }

  void setPanOffset(Offset offset) {
    _state = _state.copyWith(panOffset: offset);
    notifyListeners();
  }
}
