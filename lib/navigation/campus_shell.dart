import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/campus_theme.dart';
import '../core/widgets/campus_widgets.dart';
import '../features/auth/services/campus_session.dart';
import '../features/events/screens/events_screen.dart';
import '../features/feedback/screens/feedback_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/lost_found/screens/lost_found_screen.dart';
import '../features/past_papers/screens/past_papers_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/timetable/screens/timetable_screen.dart';

class CampusShell extends StatefulWidget {
  const CampusShell({super.key});
  @override
  State<CampusShell> createState() => _CampusShellState();
}

class _CampusShellState extends State<CampusShell> {
  int _index = 0;
  int? _timetableDay;

  void _select(int index) => setState(() {
    _index = index;
    _timetableDay = null;
  });

  void _openTimetable(int? day) => setState(() {
    _index = 1;
    _timetableDay = day;
  });

  void _open(Widget screen) =>
      Navigator.push<void>(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final session = context.watch<CampusSession>();
    final student = session.isStudent;
    final screen = switch (_index) {
      0 => HomeScreen(openTimetable: _openTimetable),
      1 => TimetableScreen(
        initialDay: _timetableDay,
        key: ValueKey(_timetableDay),
      ),
      2 => const LostFoundScreen(),
      3 => const EventsScreen(),
      _ => const PastPapersScreen(),
    };
    return Scaffold(
      appBar: AppBar(
        title: const CampusWordmark(),
        actions: [
          if (student)
            IconButton(
              tooltip: 'Profile',
              onPressed: () => _open(const ProfileScreen()),
              icon: const Icon(Icons.account_circle_outlined),
            )
          else
            PopupMenuButton<bool>(
              tooltip: 'Account and help',
              icon: const Icon(Icons.account_circle_outlined),
              onSelected: (help) =>
                  help ? _open(const FeedbackScreen()) : session.showSignIn(),
              itemBuilder: (_) => const [
                PopupMenuItem(value: false, child: Text('Sign in')),
                PopupMenuItem(value: true, child: Text('Help & Feedback')),
              ],
            ),
          const SizedBox(width: 10),
        ],
      ),
      body: screen,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: campusBorder)),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _select,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined),
              label: 'Timetable',
            ),
            NavigationDestination(
              icon: Icon(Icons.search),
              label: 'Lost & Found',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_outlined),
              label: 'Events',
            ),
            NavigationDestination(
              icon: Icon(Icons.description_outlined),
              label: 'Papers',
            ),
          ],
        ),
      ),
    );
  }
}
