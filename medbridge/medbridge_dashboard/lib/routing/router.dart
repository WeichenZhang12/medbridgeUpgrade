import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/dashboard_data.dart';
import '../data/dashboard_repository.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/flags/flags_screen.dart';
import '../features/patient_detail/patient_screen.dart';
import '../features/patients/patients_screen.dart';
import '../features/questions/inbox_screen.dart';
import '../features/shell/dashboard_shell.dart';

/// Route paths.
abstract final class Routes {
  static const signIn = '/sign-in';
  static const patients = '/patients';
  static const flags = '/flags';
  static const questions = '/questions';
  static String patient(int id) => '/patients/$id';
}

/// Pure auth guard: signed-out users only see sign-in.
String? dashboardRedirect({required bool signedIn, required String location}) {
  if (!signedIn) return location == Routes.signIn ? null : Routes.signIn;
  if (location == Routes.signIn || location == '/') return Routes.patients;
  return null;
}

/// The single router. Patient detail carries its id in the path, so a
/// reload or shared link rebuilds it.
final routerProvider = Provider<GoRouter>((ref) {
  final repo = ref.watch(repositoryProvider);

  // A new sign-in must never see the previous user's data.
  void onAuthChange() {
    ref
      ..invalidate(meProvider)
      ..invalidate(patientsProvider)
      ..invalidate(flaggedProvider)
      ..invalidate(inboxProvider);
  }

  repo.authChanges.addListener(onAuthChange);
  ref.onDispose(() => repo.authChanges.removeListener(onAuthChange));

  final router = GoRouter(
    initialLocation: Routes.patients,
    refreshListenable: repo.authChanges,
    redirect: (_, state) => dashboardRedirect(
      signedIn: repo.isSignedIn,
      location: state.matchedLocation,
    ),
    errorBuilder: (_, _) => const PatientsScreen(),
    routes: [
      GoRoute(path: Routes.signIn, builder: (_, _) => const SignInScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => DashboardShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.patients,
                builder: (_, _) => const PatientsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, s) => PatientScreen(
                      patientId:
                          int.tryParse(s.pathParameters['id'] ?? '') ?? -1,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.flags,
                builder: (_, _) => const FlagsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.questions,
                builder: (_, _) => const InboxScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
