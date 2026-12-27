import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/campus_theme.dart';
import '../../../core/utils/campus_time.dart';
import '../../../core/widgets/campus_widgets.dart';
import '../../auth/services/campus_session.dart';
import '../../events/models/campus_event.dart';
import '../../events/screens/events_screen.dart';
import '../../events/services/events_service.dart';
import '../../events/widgets/event_card.dart';
import '../../timetable/models/timetable_entry.dart';
import '../../timetable/services/timetable_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.openTimetable});
  final ValueChanged<int?> openTimetable;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final _client = context.read<CampusSession>().client;
  late final _eventsService = EventsService(_client);
  late Future<List<CampusEvent>> _events = _eventsService.browse(limit: 2);
  Future<List<TimetableEntry>>? _classes;
  String? _section;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final section = context.watch<CampusSession>().sectionId;
    if (_section == section) return;
    _section = section;
    _classes = section == null
        ? null
        : TimetableService(_client).entries(section);
  }

  Future<void> _refresh() async {
    final section = _section;
    setState(() {
      _events = _eventsService.browse(limit: 2);
      _classes = section == null
          ? null
          : TimetableService(_client).entries(section);
    });
    try {
      await Future.wait([_events, if (_classes != null) _classes!]);
    } catch (_) {} // Each section displays its own retry action.
  }

  Widget _nextCard(NextClass? next, DateTime now) => Card(
    color: campusTeal,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => widget.openTimetable(next?.entry.weekday),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 5,
                children: [
                  Text(
                    next?.entry.demo == true
                        ? 'Next class · Sample'
                        : 'Next class',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    next?.entry.subject ??
                        (_section == null
                            ? 'Choose your section'
                            : 'No upcoming classes'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  if (next != null) ...[
                    CampusMeta(
                      Icons.calendar_today_outlined,
                      next.startsAt.weekday == now.weekday
                          ? next.entry.times
                          : '${DateFormat('EEE').format(next.startsAt)} · ${next.entry.times}',
                      color: Colors.white,
                    ),
                    CampusMeta(
                      Icons.place_outlined,
                      'Room ${next.entry.room}',
                      color: Colors.white,
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.arrow_forward, color: Colors.white),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final name = context.watch<CampusSession>().profile?.name.split(' ').first;
    final now = campusNow();
    final greeting = now.hour < 12
        ? 'Good morning'
        : now.hour < 17
        ? 'Good afternoon'
        : 'Good evening';
    return CampusBody(
      onRefresh: _refresh,
      children: [
        const SizedBox(height: 9),
        Text(
          name == null ? 'Welcome to campus' : '$greeting, $name',
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w800,
            letterSpacing: -.7,
          ),
        ),
        Text(
          DateFormat('EEEE, d MMMM').format(now),
          style: const TextStyle(color: campusMuted),
        ),
        const SizedBox(height: 20),
        FutureBuilder(
          future: _classes,
          builder: (_, snapshot) {
            if (snapshot.hasError) return CampusError(onRetry: _refresh);
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CampusProgress();
            }
            final entries = snapshot.data ?? [];
            final today = entries
                .where((entry) => entry.weekday == now.weekday)
                .take(3);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _nextCard(nextClass(entries, now), now),
                const SectionTitle('Today'),
                Card(
                  child: Column(
                    children: [
                      if (today.isEmpty)
                        ListTile(
                          title: Text(
                            _section == null
                                ? 'Select a section to see classes'
                                : 'No classes scheduled today',
                          ),
                        ),
                      for (final entry in today) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 113,
                                child: Text(
                                  entry.times,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.only(left: 14),
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      left: BorderSide(color: campusBorder),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.subject,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        'Room ${entry.room}',
                                        style: const TextStyle(
                                          color: campusMuted,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                      ],
                      ListTile(
                        leading: const Icon(
                          Icons.calendar_today_outlined,
                          color: campusTeal,
                        ),
                        title: const Text(
                          'View timetable',
                          style: TextStyle(color: campusTeal),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: campusTeal,
                        ),
                        onTap: () => widget.openTimetable(null),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        const SectionTitle('Campus updates'),
        FutureBuilder(
          future: _events,
          builder: (_, snapshot) {
            if (snapshot.hasError) return CampusError(onRetry: _refresh);
            if (!snapshot.hasData) return const CampusProgress();
            if (snapshot.data!.isEmpty) {
              return const Card(
                child: ListTile(title: Text('No upcoming events')),
              );
            }
            return Column(
              spacing: 8,
              children: [
                for (final event in snapshot.data!)
                  EventCard(
                    event: event,
                    poster: _eventsService.posterUrl(event),
                    compact: true,
                    onTap: () => Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EventDetailsScreen(
                          event: event,
                          poster: _eventsService.posterUrl(event),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
