import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/dashboard_repository.dart';
import 'providers.dart';

/// Signs the user out after [idleTimeoutProvider] without a pointer or key
/// event (F10). Only runs while someone is signed in.
class IdleTimeout extends ConsumerStatefulWidget {
  const IdleTimeout({required this.child, super.key});
  final Widget child;

  @override
  ConsumerState<IdleTimeout> createState() => _IdleTimeoutState();
}

class _IdleTimeoutState extends ConsumerState<IdleTimeout> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    _restart();
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _timer?.cancel();
    super.dispose();
  }

  bool _onKey(KeyEvent _) {
    _restart();
    return false; // never consume the key
  }

  void _restart() {
    _timer?.cancel();
    _timer = Timer(ref.read(idleTimeoutProvider), _expire);
  }

  Future<void> _expire() async {
    final repo = ref.read(repositoryProvider);
    if (!repo.isSignedIn) return;
    ref.read(idleSignOutProvider.notifier).mark();
    await repo.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _restart(),
      onPointerSignal: (_) => _restart(),
      child: widget.child,
    );
  }
}
