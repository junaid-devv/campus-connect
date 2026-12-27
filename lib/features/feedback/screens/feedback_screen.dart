import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/campus_theme.dart';
import '../../../core/utils/campus_time.dart';
import '../../../core/widgets/campus_widgets.dart';
import '../../auth/services/campus_session.dart';
import '../../auth/widgets/require_sign_in.dart';
import '../models/student_feedback.dart';
import '../services/feedback_service.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key, this.showHistory = false});
  final bool showHistory;
  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  late final _service = FeedbackService(context.read<CampusSession>().client);
  late Future<List<StudentFeedback>> _history = _service.history();

  @override
  Widget build(BuildContext context) {
    final student = context.watch<CampusSession>().isStudent;
    if (student && !widget.showHistory) {
      return _FeedbackForm(
        service: _service,
        help: () => Navigator.push<void>(
          context,
          MaterialPageRoute(
            builder: (_) => const FeedbackScreen(showHistory: true),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: detailBar('Help & feedback'),
      body: CampusBody(
        children: [
          if (!student)
            FilledButton(
              onPressed: () => requireSignIn(
                context,
                'Sign in to send feedback and track your submissions.',
              ),
              child: const Text('Send feedback'),
            ),
          const SectionTitle('Frequently asked questions'),
          const Card(
            child: Column(
              children: [
                ExpansionTile(
                  title: Text('How do I change my section?'),
                  children: [
                    ListTile(
                      title: Text(
                        'Open Profile or Timetable, choose Change section, select your section and save.',
                      ),
                    ),
                  ],
                ),
                Divider(height: 1),
                ExpansionTile(
                  title: Text('Who can download past papers?'),
                  children: [
                    ListTile(
                      title: Text(
                        'Everyone can browse paper details. Sign in to download PDFs or upload papers you have permission to share.',
                      ),
                    ),
                  ],
                ),
                Divider(height: 1),
                ExpansionTile(
                  title: Text('Who can see Lost & Found contacts?'),
                  children: [
                    ListTile(
                      title: Text(
                        'Contact details are available to signed-in students. Guests can browse listings.',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (student) ...[
            const SectionTitle('My submissions'),
            FutureBuilder(
              future: _history,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const CampusProgress();
                }
                if (snapshot.hasError) {
                  return CampusError(
                    onRetry: () =>
                        setState(() => _history = _service.history()),
                  );
                }
                if (snapshot.data!.isEmpty) {
                  return const CampusState(
                    icon: Icons.inbox_outlined,
                    title: 'No feedback submitted yet',
                  );
                }
                return Column(
                  children: [
                    for (final item in snapshot.data!)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          child: ExpansionTile(
                            title: Text(item.subject),
                            subtitle: Text(
                              '${item.status} · ${campusDateLabel(item.createdAt)}',
                            ),
                            children: [
                              ListTile(
                                title: Text(item.message),
                                subtitle: Text(item.category),
                              ),
                            ],
                          ),
                        ),
                      ),
                    TextButton(
                      onPressed: () =>
                          setState(() => _history = _service.history()),
                      child: const Text('Refresh statuses'),
                    ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _FeedbackForm extends StatefulWidget {
  const _FeedbackForm({required this.service, required this.help});
  final FeedbackService service;
  final VoidCallback help;
  @override
  State<_FeedbackForm> createState() => _FeedbackFormState();
}

class _FeedbackFormState extends State<_FeedbackForm> {
  final _key = GlobalKey<FormState>();
  final _subject = TextEditingController();
  final _message = TextEditingController();
  String _category = feedbackCategories.first;
  bool _busy = false;

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await widget.service.submit(
        category: _category,
        subject: _subject.text.trim(),
        message: _message.text.trim(),
      );
      if (mounted) {
        _subject.clear();
        _message.clear();
        setState(() => _category = feedbackCategories.first);
        showMessage(context, 'Feedback submitted.');
      }
    } catch (error) {
      if (mounted) showMessage(context, failureMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: detailBar(
      'Help & feedback',
      action: IconButton(
        tooltip: 'FAQs and submissions',
        onPressed: widget.help,
        icon: const Icon(Icons.help_outline),
      ),
    ),
    body: Form(
      key: _key,
      child: CampusBody(
        children: [
          const SectionTitle('Issue type'),
          for (final category in feedbackCategories)
            Material(
              borderRadius: BorderRadius.circular(9),
              color: _category == category ? campusMint : Colors.transparent,
              child: RadioListTile<String>(
                contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                dense: true,
                value: category,
                groupValue: _category,
                title: Text(
                  category == 'Bug Report' ? 'Report an issue' : category,
                ),
                onChanged: _busy
                    ? null
                    : (value) => setState(() => _category = value!),
              ),
            ),
          const SizedBox(height: 16),
          CampusField(
            'Subject',
            child: TextFormField(
              controller: _subject,
              maxLength: 120,
              decoration: const InputDecoration(counterText: ''),
              validator: (value) => requiredText(value, min: 3),
            ),
          ),
          const SizedBox(height: 12),
          CampusField(
            'Message',
            child: TextFormField(
              controller: _message,
              maxLength: 3000,
              minLines: 5,
              maxLines: 8,
              decoration: const InputDecoration(
                hintText: 'Tell us what happened',
              ),
              validator: (value) => requiredText(value, min: 5),
            ),
          ),
          FilledButton(
            onPressed: _busy ? null : _send,
            child: Text(_busy ? 'Submitting…' : 'Submit feedback'),
          ),
        ],
      ),
    ),
  );
}
