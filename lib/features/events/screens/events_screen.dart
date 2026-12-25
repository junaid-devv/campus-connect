import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/campus_time.dart';
import '../../../core/widgets/campus_widgets.dart';
import '../../auth/services/campus_session.dart';
import '../models/campus_event.dart';
import '../services/events_service.dart';
import '../widgets/event_card.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});
  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final _search = TextEditingController();
  late final _service = EventsService(context.read<CampusSession>().client);
  late Future<List<CampusEvent>> _events = _load();
  bool _upcoming = true;
  String? _category;

  Future<List<CampusEvent>> _load() => _service.browse(
    upcoming: _upcoming,
    category: _category,
    search: _search.text,
  );
  Future<void> _refresh() async {
    setState(() => _events = _load());
    try {
      await _events;
    } catch (_) {}
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _events,
    builder: (context, snapshot) => CampusBody(
      onRefresh: _refresh,
      children: [
        const SectionTitle('Events', large: true),
        CampusSegments<bool>(
          options: const {true: 'Upcoming', false: 'All'},
          value: _upcoming,
          onChanged: (value) {
            _upcoming = value;
            if (value) {
              _search.clear();
              _category = null;
            }
            _refresh();
          },
        ),
        if (!_upcoming) ...[
          const SizedBox(height: 10),
          TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _refresh(),
            decoration: InputDecoration(
              labelText: 'Search events',
              suffixIcon: IconButton(
                onPressed: _refresh,
                icon: const Icon(Icons.search),
                tooltip: 'Search events',
              ),
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _category ?? 'All categories',
            decoration: const InputDecoration(labelText: 'Category'),
            items: ['All categories', ...eventCategories]
                .map(
                  (value) => DropdownMenuItem(value: value, child: Text(value)),
                )
                .toList(),
            onChanged: (value) {
              _category = value == 'All categories' ? null : value;
              _refresh();
            },
          ),
        ],
        const SizedBox(height: 14),
        if (snapshot.connectionState != ConnectionState.done)
          const CampusProgress()
        else if (snapshot.hasError)
          CampusError(onRetry: _refresh)
        else if (snapshot.data!.isEmpty)
          const CampusState(
            icon: Icons.event_busy_outlined,
            title: 'No events found',
            message: 'Try changing your search or filters.',
          )
        else
          for (final event in snapshot.data!)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: EventCard(
                event: event,
                poster: _service.posterUrl(event),
                onTap: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EventDetailsScreen(
                      event: event,
                      poster: _service.posterUrl(event),
                    ),
                  ),
                ),
              ),
            ),
      ],
    ),
  );
}

class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({
    super.key,
    required this.event,
    required this.poster,
  });
  final CampusEvent event;
  final String? poster;

  Future<void> _saveCalendar(BuildContext context) async {
    String escape(String value) => value
        .replaceAll('\\', r'\\')
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll('\n', r'\n')
        .replaceAll(',', r'\,')
        .replaceAll(';', r'\;');
    final format = DateFormat("yyyyMMdd'T'HHmmss'Z'");
    final calendar = [
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//Campus Connect//Events//EN',
      'BEGIN:VEVENT',
      'UID:${event.id}@campusconnect.app',
      'DTSTAMP:${format.format(DateTime.now().toUtc())}',
      'DTSTART:${format.format(event.startsAt.toUtc())}',
      'SUMMARY:${escape(event.title)}',
      'LOCATION:${escape(event.venue)}',
      'DESCRIPTION:${escape(event.description)}',
      'END:VEVENT',
      'END:VCALENDAR',
      '',
    ].join('\r\n');
    try {
      await FilePicker.saveFile(
        fileName: 'campus-event.ics',
        bytes: utf8.encode(calendar),
      );
    } catch (error) {
      if (context.mounted) showMessage(context, failureMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: detailBar('Event details'),
    body: CampusBody(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: EventPoster(url: poster, aspect: 1.55),
        ),
        SectionTitle(
          event.title,
          large: true,
          trailing: event.demo ? const ValuePill('Sample') : null,
        ),
        CampusMeta(
          Icons.calendar_today_outlined,
          campusEventDate(event.startsAt),
        ),
        const SizedBox(height: 9),
        CampusMeta(Icons.place_outlined, event.venue),
        const SizedBox(height: 9),
        CampusMeta(Icons.groups_outlined, event.organiser),
        const Divider(height: 27),
        Text(event.description),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => _saveCalendar(context),
          icon: const Icon(Icons.event_available_outlined),
          label: const Text('Add to calendar'),
        ),
      ],
    ),
  );
}
