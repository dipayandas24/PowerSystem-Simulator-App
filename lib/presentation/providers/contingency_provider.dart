import 'package:flutter_riverpod/flutter_riverpod.dart';

final contingencyModeProvider =
    StateProvider<bool>(
  (ref) => false,
);