import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:med_ui/med_ui.dart';
import 'package:medbridge_client/medbridge_client.dart';

/// Resolves one [AsyncValue] into exactly one of loading / error / content.
/// A refresh keeps the previous content on screen.
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody({
    required this.value,
    required this.onRetry,
    required this.builder,
    super.key,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    return value.when(
      skipLoadingOnRefresh: true,
      loading: () => const DelayedSkeleton(),
      error: (e, _) => LoadError(error: e, onRetry: onRetry),
      data: builder,
    );
  }
}

/// Plain cause + next step; the server's access message when it sent one.
class LoadError extends StatelessWidget {
  const LoadError({required this.error, required this.onRetry, super.key});
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = MedL10n.of(context);
    final d = MedDims.of(context);
    final e = error;
    final message = e is AccessDeniedException ? e.message : l.dashLoadFailed;
    return Center(
      child: Padding(
        padding: EdgeInsetsDirectional.all(d.gapL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: d.gapM),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(l.tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}

/// Table-shaped skeleton, shown only after the design-system delay so fast
/// loads never flash (A13.5).
class DelayedSkeleton extends StatefulWidget {
  const DelayedSkeleton({super.key});

  @override
  State<DelayedSkeleton> createState() => _DelayedSkeletonState();
}

class _DelayedSkeletonState extends State<DelayedSkeleton> {
  bool _show = false;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer ??= Timer(MedDims.of(context).skeletonDelay, () {
      if (mounted) setState(() => _show = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return const SizedBox.shrink();
    final d = MedDims.of(context);
    final c = MedColors.of(context);
    return Semantics(
      label: MedL10n.of(context).dashLoading,
      child: ListView(
        padding: EdgeInsetsDirectional.all(d.gapM),
        children: [
          for (var i = 0; i < 5; i++)
            Container(
              height: d.minTarget,
              margin: EdgeInsetsDirectional.only(bottom: d.gapS),
              decoration: BoxDecoration(
                color: c.hairline.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(d.radius),
              ),
            ),
        ],
      ),
    );
  }
}
