import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/campus_theme.dart';
import '../../../core/widgets/campus_widgets.dart';
import '../../auth/services/campus_session.dart';
import '../models/timetable_entry.dart';
import '../services/timetable_service.dart';

class SectionPickerScreen extends StatefulWidget {
  const SectionPickerScreen({super.key, this.onboarding = false});
  final bool onboarding;

  @override
  State<SectionPickerScreen> createState() => _SectionPickerScreenState();
}

class _SectionPickerScreenState extends State<SectionPickerScreen> {
  late Future<List<CampusSection>> _sections = _load();
  String? _selection;
  bool _saving = false;

  Future<List<CampusSection>> _load() {
    final session = context.read<CampusSession>();
    return TimetableService(session.client).sections(
      batch: session.profile?.batch,
      programme: session.profile?.programme,
    );
  }

  Future<void> _save(String id) async {
    setState(() => _saving = true);
    try {
      await context.read<CampusSession>().saveSection(id);
      if (mounted && !widget.onboarding) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) showMessage(context, failureMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<CampusSession>();
    final selected = _selection ?? session.sectionId;
    return Scaffold(
      appBar: detailBar('Academic section'),
      body: FutureBuilder(
        future: _sections,
        builder: (context, snapshot) => CampusBody(
          footer: snapshot.data?.isNotEmpty == true
              ? FilledButton(
                  onPressed: _saving || selected == null
                      ? null
                      : () => _save(selected),
                  child: Text(_saving ? 'Saving…' : 'Continue'),
                )
              : null,
          children: [
            const SectionTitle('Select your section', large: true),
            Text(
              session.isStudent
                  ? 'Choose your class section to see your timetable.'
                  : 'Browse a section’s timetable for this session.',
              style: const TextStyle(color: campusMuted, fontSize: 16),
            ),
            if (session.profile case final profile?) ...[
              const SizedBox(height: 22),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.school_outlined, color: campusTeal),
                  title: const Text(
                    'Programme',
                    style: TextStyle(color: campusMuted, fontSize: 13),
                  ),
                  subtitle: Text(
                    '${profile.programme == 'BCS' ? 'BS Computer Science' : profile.programme} · ${profile.batch}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: campusInk,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 22),
            if (snapshot.connectionState != ConnectionState.done)
              const CampusProgress()
            else if (snapshot.hasError)
              CampusError(onRetry: () => setState(() => _sections = _load()))
            else if (snapshot.data!.isEmpty)
              const CampusState(
                icon: Icons.event_busy_outlined,
                title: 'No matching sections',
                message:
                    'Section schedules will appear after the campus team adds them.',
              )
            else ...[
              for (final section in snapshot.data!)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    color: selected == section.id ? campusMint : Colors.white,
                    child: ListTile(
                      selected: selected == section.id,
                      onTap: _saving
                          ? null
                          : () => setState(() => _selection = section.id),
                      leading: Icon(
                        selected == section.id
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: selected == section.id
                            ? campusTeal
                            : campusMuted,
                      ),
                      title: Text(
                        section.code,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: session.isStudent
                          ? null
                          : Text('${section.programme} · ${section.batch}'),
                    ),
                  ),
                ),
            ],
            if (widget.onboarding)
              TextButton(
                onPressed: _saving ? null : session.deferSection,
                child: const Text('Continue without a section'),
              ),
          ],
        ),
      ),
    );
  }
}
