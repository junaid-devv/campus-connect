import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/theme/campus_theme.dart';
import 'core/widgets/campus_widgets.dart';
import 'features/auth/screens/auth_screen.dart';
import 'features/auth/services/campus_session.dart';
import 'features/profile/screens/profile_screen.dart';
import 'features/timetable/screens/section_picker_screen.dart';
import 'navigation/campus_shell.dart';

class CampusApp extends StatelessWidget {
  const CampusApp({super.key, required this.client});
  final SupabaseClient client;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => CampusSession(client),
    child: MaterialApp(
      title: 'Campus Connect',
      debugShowCheckedModeBanner: false,
      theme: campusTheme(),
      builder: _campusViewport,
      home: const _SessionGate(),
    ),
  );
}

Widget _campusViewport(BuildContext context, Widget? screen) => ColoredBox(
  color: const Color(0xFFECEDEF),
  child: Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 414),
      child: ClipRect(child: screen),
    ),
  ),
);

class _SessionGate extends StatelessWidget {
  const _SessionGate();

  @override
  Widget build(BuildContext context) {
    final session = context.watch<CampusSession>();
    if (session.recovering) {
      return const AuthScreen(
        key: ValueKey('password-recovery'),
        initialMode: AuthMode.recovery,
      );
    }
    if (!session.isStudent) {
      if (session.guest) return const CampusShell(key: ValueKey('guest'));
      return AuthScreen(
        key: ValueKey(session.startOnSignup ? 'sign-up' : 'sign-in'),
        initialMode: session.startOnSignup ? AuthMode.signUp : AuthMode.signIn,
      );
    }
    if (session.loadingProfile && session.profile == null) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [CampusLogo(size: 75), CampusProgress()],
          ),
        ),
      );
    }
    if (session.profileError != null && session.profile == null) {
      return Scaffold(
        appBar: AppBar(title: const CampusWordmark()),
        body: CampusBody(
          children: [
            CampusError(onRetry: session.refreshProfile),
            TextButton(
              onPressed: session.signOut,
              child: const Text('Sign out'),
            ),
          ],
        ),
      );
    }
    if (session.profile == null) return const ProfileScreen(onboarding: true);
    if (session.sectionId == null && !session.sectionDeferred) {
      return const SectionPickerScreen(onboarding: true);
    }
    return CampusShell(key: ValueKey(session.userId));
  }
}

class SetupApp extends StatelessWidget {
  const SetupApp({super.key, this.initializationFailed = false});
  final bool initializationFailed;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Campus Connect',
    debugShowCheckedModeBanner: false,
    theme: campusTheme(),
    home: Scaffold(
      appBar: AppBar(title: const CampusWordmark()),
      body: CampusBody(
        children: [
          const SizedBox(height: 22),
          CampusState(
            icon: Icons.settings_outlined,
            title: initializationFailed
                ? 'Connection setup failed'
                : 'Set up Campus Connect',
            message:
                'Provide the Supabase project URL and publishable key in a local configuration file. See docs/SUPABASE_SETUP.md.',
          ),
        ],
      ),
    ),
  );
}
