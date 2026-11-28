import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medbridge_client/medbridge_client.dart';

/// The Serverpod client, created once in `bootstrap()` and overridden there.
final clientProvider = Provider<Client>(
  (ref) => throw StateError('clientProvider must be overridden in bootstrap'),
);

/// Idle time after which the dashboard signs out (F10: 15 minutes).
final idleTimeoutProvider = Provider<Duration>(
  (ref) => const Duration(minutes: 15),
);

/// Whether the last sign-out was caused by the idle timeout.
class IdleSignOutNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void mark() => state = true;
  void clear() => state = false;
}

final idleSignOutProvider = NotifierProvider<IdleSignOutNotifier, bool>(
  IdleSignOutNotifier.new,
);

/// Row density toggle for the tables (A13.4).
class DensityNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void toggle() => state = !state;
}

final compactRowsProvider = NotifierProvider<DensityNotifier, bool>(
  DensityNotifier.new,
);

/// The visual density for the current toggle.
VisualDensity densityFor(bool compact) =>
    compact ? VisualDensity.compact : VisualDensity.standard;
