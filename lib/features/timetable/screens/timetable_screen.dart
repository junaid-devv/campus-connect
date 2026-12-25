import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/campus_theme.dart';
import '../../../core/utils/campus_time.dart';
import '../../../core/widgets/campus_widgets.dart';
import '../../auth/services/campus_session.dart';
import '../models/timetable_entry.dart';
import '../services/timetable_service.dart';
import 'section_picker_screen.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key, this.initialDay});
  final int? initialDay;
  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  late int _day =
      widget.initialDay ?? (campusNow().weekday <= 5 ? campusNow().weekday : 1);
  late final _service = TimetableService(context.read<CampusSession>().client);
  String? _loadedSection;
  Future<({CampusSection? section, List<TimetableEntry> entries})>? _results;

  Future<({CampusSection? section, List<TimetableEntry> entries})> _load(
    String id,
  ) async => (
    section: await _service.section(id),
    entries: await _service.entries(id),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final section = context.watch<CampusSession>().sectionId;
    if (_loadedSection != section) {
      _loadedSection = section;
      _results = section == null ? null : _load(section);
    }
  }

  Future<void> _reload() async {
    final id = _loadedSection;
    if (id == null) return;
    setState(() => _results = _load(id));
    try {
      await _results;
    } catch (_) {}
  }

  void _pickSection() => Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (_) => const SectionPickerScreen()),
  );

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _results,
    builder: (context, snapshot) {
      final entries =
          snapshot.data?.entries
              .where((entry) => entry.weekday == _day)
              .toList() ??
          [];
      final next = nextClass(snapshot.data?.entries ?? [], campusNow());
      return CampusBody(
        onRefresh: _loadedSection == null ? null : _reload,
        children: [
          const SectionTitle('Timetable', large: true),
          Card(
            child: ListTile(
              onTap: _pickSection,
              title: Text(snapshot.data?.section?.code ?? 'Choose a section'),
              trailing: const Icon(Icons.expand_more),
            ),
          ),
          const SizedBox(height: 12),
          CampusSegments<int>(
            options: const {1: 'Mon', 2: 'Tue', 3: 'Wed', 4: 'Thu', 5: 'Fri'},
            value: _day,
            onChanged: (day) => setState(() => _day = day),
          ),
          const SizedBox(height: 12),
          if (_loadedSection == null)
            const CampusState(
              icon: Icons.calendar_today_outlined,
              title: 'Choose your section',
              message: 'Classes are organised by section.',
            )
          else if (snapshot.connectionState != ConnectionState.done)
            const CampusProgress()
          else if (snapshot.hasError)
            CampusError(onRetry: _reload)
          else if (entries.isEmpty)
            const CampusState(
              icon: Icons.event_busy_outlined,
              title: 'No classes scheduled',
              message: 'Try choosing another day.',
            )
          else ...[
            for (final entry in entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: TimetableClassCard(
                  entry: entry,
                  highlight: next?.entry == entry,
                ),
              ),
            if (entries.any((entry) => entry.demo))
              const Text(
                'Sample classes are included in this timetable.',
                style: TextStyle(color: campusMuted, fontSize: 12),
              ),
          ],
        ],
      );
    },
  );
}

class TimetableClassCard extends StatelessWidget {
  const TimetableClassCard({
    super.key,
    required this.entry,
    this.highlight = false,
  });
  final TimetableEntry entry;
  final bool highlight;

  @override
  Widget build(BuildContext context) => Card(
    color: highlight ? campusMint : campusSurface,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        spacing: 14,
        children: [
          SizedBox(
            width: 54,
            child: Text(
              entry.start.split(':').take(2).join(':'),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.only(left: 14),
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: campusBorder)),
              ),
              child: Tooltip(
                message: '${entry.code} · ${entry.teacher} · ${entry.times}',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      entry.subject,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    CampusMeta(Icons.place_outlined, 'Room ${entry.room}'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
