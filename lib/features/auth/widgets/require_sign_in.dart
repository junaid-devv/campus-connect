import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/campus_session.dart';

enum _AuthChoice { signIn, signUp }

Future<bool> requireSignIn(BuildContext context, String reason) async {
  final session = context.read<CampusSession>();
  if (session.isStudent) return true;
  final choice = await showModalBottomSheet<_AuthChoice>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Sign in required',
              style: Theme.of(sheet).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(reason),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pop(sheet, _AuthChoice.signIn),
              child: const Text('Sign in'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pop(sheet, _AuthChoice.signUp),
              child: const Text('Create account'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(sheet),
              child: const Text('Continue as guest'),
            ),
          ],
        ),
      ),
    ),
  );
  if (choice != null && context.mounted) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    session.showSignIn(signUp: choice == _AuthChoice.signUp);
  }
  return false;
}
