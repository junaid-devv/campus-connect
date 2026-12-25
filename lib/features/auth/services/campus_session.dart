import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../profile/models/student_profile.dart';

class CampusSession extends ChangeNotifier {
  CampusSession(this.client) {
    _subscription = client.auth.onAuthStateChange.listen(
      _onAuthChange,
      onError: (Object _) {},
    );
    if (client.auth.currentUser != null) unawaited(refreshProfile());
  }

  final SupabaseClient client;
  late final StreamSubscription<AuthState> _subscription;
  StudentProfile? profile;
  Object? profileError;
  bool loadingProfile = false;
  bool guest = false;
  bool startOnSignup = false;
  bool recovering = false;
  bool sectionDeferred = false;
  String? guestSectionId;
  String? _profileUserId;
  int _request = 0;

  String? get userId => client.auth.currentUser?.id;
  bool get isStudent => userId != null && !recovering;
  String? get sectionId => isStudent ? profile?.sectionId : guestSectionId;

  void _onAuthChange(AuthState state) {
    if (state.event == AuthChangeEvent.passwordRecovery) {
      recovering = true;
      guest = false;
      notifyListeners();
      return;
    }
    if (state.session == null) {
      _request++;
      _profileUserId = null;
      profile = null;
      profileError = null;
      loadingProfile = false;
      recovering = false;
      sectionDeferred = false;
      notifyListeners();
    } else if (state.session!.user.id != _profileUserId && !recovering) {
      guest = false;
      guestSectionId = null;
      unawaited(refreshProfile());
    }
  }

  Future<void> refreshProfile() async {
    final id = userId;
    final request = ++_request;
    if (id == null) return;
    loadingProfile = true;
    profileError = null;
    _profileUserId = id;
    notifyListeners();
    try {
      final row = await client
          .from('profiles')
          .select()
          .eq('id', id)
          .maybeSingle();
      if (request != _request) return;
      profile = row == null ? null : StudentProfile.fromJson(row);
    } catch (error) {
      if (request == _request) profileError = error;
    } finally {
      if (request == _request) {
        loadingProfile = false;
        notifyListeners();
      }
    }
  }

  void enterGuest() {
    guest = true;
    notifyListeners();
  }

  void showSignIn({bool signUp = false}) {
    startOnSignup = signUp;
    guest = false;
    notifyListeners();
  }

  void deferSection() {
    sectionDeferred = true;
    notifyListeners();
  }

  Future<void> saveSection(String id) async {
    if (isStudent) {
      await client
          .from('profiles')
          .update({'section_id': id})
          .eq('id', userId!);
      await refreshProfile();
    } else {
      guestSectionId = id;
      notifyListeners();
    }
  }

  Future<void> finishRecovery() async {
    recovering = false;
    await refreshProfile();
  }

  Future<void> signOut() async {
    startOnSignup = false;
    guest = false;
    await client.auth.signOut();
  }

  @override
  void dispose() {
    _request++;
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
