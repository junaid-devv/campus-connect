import 'package:flutter/material.dart';

import '../../../core/theme/campus_theme.dart';
import '../../../core/utils/campus_time.dart';
import '../../../core/widgets/campus_widgets.dart';
import '../models/campus_event.dart';

class EventPoster extends StatelessWidget {
  const EventPoster({super.key, required this.url, this.aspect = 2.6});
  final String? url;
  final double aspect;
  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: campusMint,
      alignment: Alignment.center,
      child: const Icon(Icons.event_outlined, color: campusTeal, size: 42),
    );
    return AspectRatio(
      aspectRatio: aspect,
      child: url == null
          ? placeholder
          : Image.network(
              url!,
              fit: BoxFit.cover,
              width: double.infinity,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}

class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.poster,
    required this.onTap,
    this.compact = false,
  });
  final CampusEvent event;
  final String? poster;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!compact) EventPoster(url: poster),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 4,
            ),
            leading: compact
                ? const CircleAvatar(
                    backgroundColor: campusMint,
                    radius: 17,
                    child: Icon(
                      Icons.event_outlined,
                      color: campusTeal,
                      size: 21,
                    ),
                  )
                : null,
            title: Text(
              event.title,
              style: TextStyle(
                fontSize: compact ? 15 : 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: compact
                ? Text('${campusEventDate(event.startsAt)}\n${event.venue}')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 3,
                    children: [
                      CampusMeta(
                        Icons.calendar_today_outlined,
                        campusEventDate(event.startsAt),
                      ),
                      CampusMeta(Icons.place_outlined, event.venue),
                    ],
                  ),
            trailing: compact ? null : const Icon(Icons.chevron_right),
          ),
          if (event.demo)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 9),
              child: Text(
                'Sample event',
                style: TextStyle(fontSize: 11, color: campusMuted),
              ),
            ),
        ],
      ),
    ),
  );
}
