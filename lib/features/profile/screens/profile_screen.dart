import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/campus_theme.dart';
import '../../../core/widgets/campus_widgets.dart';
import '../../auth/services/campus_session.dart';
import '../../feedback/screens/feedback_screen.dart';
import '../../timetable/models/timetable_entry.dart';
import '../../timetable/screens/section_picker_screen.dart';
import '../../timetable/services/timetable_service.dart';
import '../models/student_profile.dart';
import '../services/profile_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.onboarding = false});
  final bool onboarding;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: context.read<CampusSession>().profile?.name,
  );
  final _registration = TextEditingController();
  String? _sectionId;
  Future<CampusSection?>? _section;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final session = context.watch<CampusSession>();
    if (_sectionId != session.sectionId) {
      _sectionId = session.sectionId;
      _section = _sectionId == null
          ? null
          : TimetableService(session.client).section(_sectionId!);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _registration.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final session = context.read<CampusSession>();
    final service = ProfileService(session.client);
    setState(() => _busy = true);
    try {
      if (widget.onboarding) {
        await service.create(
          name: _name.text.trim(),
          registration: _registration.text,
        );
      } else {
        await service.saveName(_name.text.trim());
      }
      await session.refreshProfile();
      if (mounted && !widget.onboarding) {
        showMessage(context, 'Profile updated.');
      }
    } catch (error) {
      if (mounted) showMessage(context, failureMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    final session = context.read<CampusSession>();
    try {
      await session.signOut();
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (mounted) showMessage(context, failureMessage(error));
    }
  }

  Widget _nameField() => TextFormField(
    controller: _name,
    maxLength: 100,
    textCapitalization: TextCapitalization.words,
    decoration: const InputDecoration(labelText: 'Full name', counterText: ''),
    validator: (value) => requiredText(value, min: 2),
  );

  Widget _saveButton() => FilledButton(
    onPressed: _busy ? null : _save,
    child: Text(_busy ? 'Saving…' : 'Save profile'),
  );

  @override
  Widget build(BuildContext context) {
    final session = context.watch<CampusSession>();
    final profile = session.profile;
    return Scaffold(
      appBar: detailBar('Profile'),
      body: Form(
        key: _form,
        child: CampusBody(
          children: [
            if (profile != null) ...[
              ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                leading: CircleAvatar(
                  radius: 39,
                  backgroundColor: campusMint,
                  child: Text(
                    profile.name
                        .trim()
                        .split(RegExp(r'\s+'))
                        .take(2)
                        .map((name) => name.isEmpty ? '' : name[0])
                        .join()
                        .toUpperCase(),
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      color: campusTeal,
                    ),
                  ),
                ),
                title: Text(
                  profile.name,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle: Text(
                  profile.registrationNumber,
                  style: const TextStyle(fontSize: 16, color: campusMuted),
                ),
              ),
              const SectionTitle('Academic information'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Programme'),
                      trailing: Text(
                        profile.programme == 'BCS'
                            ? 'BS Computer Science'
                            : profile.programme,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Batch'),
                      trailing: Text(profile.batch),
                    ),
                    const Divider(height: 1),
                    FutureBuilder(
                      future: _section,
                      builder: (context, snapshot) => ListTile(
                        title: const Text('Section'),
                        trailing: Text(
                          snapshot.data?.code ??
                              (_sectionId == null
                                  ? 'Choose your section'
                                  : 'View section options'),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.swap_horiz, color: campusTeal),
                      title: const Text('Change section'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SectionPickerScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SectionTitle('Account actions'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.help_outline),
                      title: const Text('Help & feedback'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FeedbackScreen(),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ExpansionTile(
                      leading: const Icon(Icons.edit_outlined),
                      title: const Text('Edit name'),
                      childrenPadding: const EdgeInsets.all(12),
                      children: [
                        _nameField(),
                        const SizedBox(height: 10),
                        _saveButton(),
                      ],
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.logout),
                      title: const Text('Log out'),
                      onTap: _signOut,
                    ),
                  ],
                ),
              ),
            ] else ...[
              const SectionTitle('Complete your profile', large: true),
              _nameField(),
              const SizedBox(height: 12),
              TextFormField(
                controller: _registration,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'University registration number',
                ),
                validator: validateRegistration,
              ),
              const SizedBox(height: 14),
              _saveButton(),
              TextButton(onPressed: _signOut, child: const Text('Sign out')),
            ],
          ],
        ),
      ),
    );
  }
}
