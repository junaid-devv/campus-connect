import 'dart:convert';

import 'package:campus_connect/app.dart';
import 'package:campus_connect/features/auth/screens/auth_screen.dart';
import 'package:campus_connect/features/lost_found/services/lost_found_service.dart';
import 'package:campus_connect/features/past_papers/services/past_papers_service.dart';
import 'package:campus_connect/features/profile/models/student_profile.dart';
import 'package:campus_connect/features/timetable/models/timetable_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest.dart' as timezone;

void main() {
  setUpAll(timezone.initializeTimeZones);

  testWidgets('missing Supabase configuration has a setup screen', (
    tester,
  ) async {
    await tester.pumpWidget(const SetupApp());
    expect(find.text('Set up Campus Connect'), findsOneWidget);
    expect(find.bySemanticsLabel('Campus Connect logo'), findsOneWidget);
  });

  testWidgets('guests browse and see the sign-in sheet for a private action', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final client = (await tester.runAsync(() async {
      return SupabaseClient(
        'https://campus.example.invalid',
        'local-test-key',
        httpClient: MockClient(
          (request) async => http.Response(
            '[]',
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          ),
        ),
      );
    }))!;
    await tester.pumpWidget(CampusApp(client: client));
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsOneWidget);
    await tester.tap(find.text('Skip for now'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to campus'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Lost & Found'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No items found'), findsOneWidget);
    await tester.tap(find.text('Report item'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in required'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);
    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();
    expect(find.text('Report item'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(client.dispose);
  });

  test(
    'feature services send filters to Supabase and parse returned records',
    () async {
      final studentId = '10101010-1010-4010-8010-101010101010';
      final requests = <http.Request>[];
      final client = SupabaseClient(
        'https://campus.example.invalid',
        'local-test-key',
        httpClient: MockClient((request) async {
          requests.add(request);
          final lost = request.url.path.endsWith('browse_lost_found');
          final row = lost
              ? {
                  'id': 'lost1',
                  'user_id': studentId,
                  'title': 'Test camera',
                  'description': 'Found outside the library.',
                  'item_type': 'Found',
                  'category': 'Electronics',
                  'location': 'Library',
                  'item_date': '2026-12-18',
                  'created_at': '2026-12-18T10:00:00Z',
                  'image_path': null,
                  'status': 'Open',
                }
              : {
                  'id': 'paper1',
                  'user_id': studentId,
                  'subject_name': 'Test Database Systems',
                  'subject_code': 'CSC321',
                  'teacher_name': 'Sample Teacher',
                  'semester': 5,
                  'exam_type': 'Midterm',
                  'year': 2025,
                  'description': '',
                  'storage_path': '$studentId/sample.pdf',
                  'created_at': '2026-12-18T10:00:00Z',
                  'is_published': true,
                };
          return http.Response(
            jsonEncode([row]),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(client.dispose);
      final lost = await LostFoundService(
        client,
      ).browse(search: 'camera', type: 'Found', category: 'Electronics');
      final papers = await PastPapersService(
        client,
      ).browse('Teacher', 5, 'Midterm');
      expect(lost.single.title, 'Test camera');
      expect(papers.single.subject, 'Test Database Systems');
      expect(requests[0].url.path, '/rest/v1/rpc/browse_lost_found');
      expect(jsonDecode(requests[0].body), {
        'p_search': 'camera',
        'p_type': 'Found',
        'p_category': 'Electronics',
      });
      expect(requests[1].url.path, '/rest/v1/rpc/browse_past_papers');
      expect(jsonDecode(requests[1].body), {
        'p_search': 'Teacher',
        'p_semester': 5,
        'p_exam_type': 'Midterm',
      });
    },
  );

  test(
    'registration validation normalizes input and rejects ambiguous format',
    () {
      expect(normalizeRegistration(' fa24-bcs-999999 '), 'FA24-BCS-999999');
      expect(validateRegistration(' fa24-bcs-999999 '), isNull);
      expect(validateRegistration('BCS-173'), isNotNull);
    },
  );

  test('next class follows campus time and advances after the last class', () {
    const monday = TimetableEntry(
      weekday: 1,
      start: '10:00:00',
      end: '11:30:00',
      subject: 'Database Systems',
      code: 'CSC321',
      teacher: 'Sample Teacher',
      room: 'Lab 3',
    );
    const friday = TimetableEntry(
      weekday: 5,
      start: '09:00:00',
      end: '10:30:00',
      subject: 'Operating Systems',
      code: 'CSC310',
      teacher: 'Sample Teacher',
      room: 'B-204',
    );
    final entries = [monday, friday];
    expect(nextClass(entries, DateTime.utc(2026, 12, 21, 5))?.entry, monday);
    expect(nextClass(entries, DateTime.utc(2026, 12, 21, 5, 1))?.entry, friday);
    final rollover = nextClass(entries, DateTime.utc(2026, 12, 25, 6));
    expect(rollover?.startsAt.toUtc(), DateTime.utc(2026, 12, 28, 5));
    expect(nextClass([], DateTime.utc(2026, 12, 25)), isNull);
  });

  test('PDF validation checks the byte signature', () {
    expect(isPdf(utf8.encode('%PDF-1.7')), isTrue);
    expect(isPdf(utf8.encode('Not a PDF')), isFalse);
    expect(isPdf(utf8.encode('%P')), isFalse);
  });
}
