import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../../core/widgets/campus_widgets.dart';
import '../models/past_paper.dart';
import '../services/past_papers_service.dart';

class PaperUploadScreen extends StatefulWidget {
  const PaperUploadScreen({super.key, required this.service});
  final PastPapersService service;

  @override
  State<PaperUploadScreen> createState() => _PaperUploadScreenState();
}

class _PaperUploadScreenState extends State<PaperUploadScreen> {
  final _form = GlobalKey<FormState>();
  final _subject = TextEditingController();
  final _code = TextEditingController();
  final _teacher = TextEditingController();
  final _year = TextEditingController(text: DateTime.now().year.toString());
  final _description = TextEditingController();
  int _semester = 1;
  String _exam = examTypes.first;
  bool _permission = false;
  bool _busy = false;
  Uint8List? _bytes;
  String? _name;
  String? _id;
  List<Object?>? _attemptFields;

  @override
  void dispose() {
    for (final controller in [_subject, _code, _teacher, _year, _description]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _choose() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );
      final file = result?.files.single;
      if (file == null) return;
      final bytes = file.bytes;
      if (file.size > maxPdfBytes || bytes == null || !isPdf(bytes)) {
        throw const CampusFailure('Choose a valid PDF no larger than 10 MB.');
      }
      if (!mounted) return;
      setState(() {
        _bytes = bytes;
        _name = file.name;
        _attemptFields = null;
      });
    } catch (error) {
      if (mounted) showMessage(context, failureMessage(error));
    }
  }

  Future<void> _upload() async {
    if (!_form.currentState!.validate()) return;
    if (_bytes == null || !_permission) {
      showMessage(
        context,
        _bytes == null
            ? 'Choose a PDF first.'
            : 'Confirm that you have permission to share it.',
      );
      return;
    }
    final fields = [
      _subject.text.trim(),
      _code.text.trim(),
      _teacher.text.trim(),
      _semester,
      _exam,
      int.parse(_year.text.trim()),
      _description.text.trim(),
    ];
    if (_attemptFields?.join('\u0000') != fields.join('\u0000')) {
      _id = const Uuid().v4();
      _attemptFields = fields;
    }
    setState(() => _busy = true);
    try {
      await widget.service.upload(
        id: _id!,
        subject: _subject.text.trim(),
        code: _code.text.trim(),
        semester: _semester,
        teacher: _teacher.text.trim(),
        exam: _exam,
        year: int.parse(_year.text.trim()),
        description: _description.text.trim(),
        bytes: _bytes!,
      );
      if (!mounted) return;
      showMessage(context, 'Your paper was published.');
      Navigator.pop(context, true);
    } catch (error) {
      if (mounted) showMessage(context, failureMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(TextEditingController controller, String label, int maximum) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: CampusField(
          label,
          child: TextFormField(
            controller: controller,
            enabled: !_busy,
            maxLength: maximum,
            decoration: const InputDecoration(counterText: ''),
            validator: (value) => requiredText(value, min: 2),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: detailBar('Upload paper'),
    body: Form(
      key: _form,
      child: CampusBody(
        children: [
          CampusFileButton(
            onPressed: _busy ? null : _choose,
            icon: Icons.description_outlined,
            label: _name ?? 'Choose PDF',
            height: 130,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('PDF only · up to 10 MB'),
          ),
          _field(_subject, 'Subject', 120),
          CampusField(
            'Semester',
            child: DropdownButtonFormField<int>(
              value: _semester,
              items: [
                for (var number = 1; number <= 12; number++)
                  DropdownMenuItem(value: number, child: Text('$number')),
              ],
              onChanged: _busy
                  ? null
                  : (value) => setState(() => _semester = value!),
            ),
          ),
          const SizedBox(height: 12),
          _field(_teacher, 'Teacher name', 100),
          CampusField(
            'Exam type',
            child: DropdownButtonFormField<String>(
              value: _exam,
              items: examTypes
                  .map(
                    (exam) => DropdownMenuItem(value: exam, child: Text(exam)),
                  )
                  .toList(),
              onChanged: _busy
                  ? null
                  : (value) => setState(() => _exam = value!),
            ),
          ),
          const SizedBox(height: 12),
          _field(_code, 'Subject code', 24),
          CampusField(
            'Exam year',
            child: TextFormField(
              controller: _year,
              enabled: !_busy,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: const InputDecoration(counterText: ''),
              validator: (value) {
                final year = int.tryParse(value?.trim() ?? '');
                return year == null || year < 1980 || year > DateTime.now().year
                    ? 'Enter a year between 1980 and the current year.'
                    : null;
              },
            ),
          ),
          const SizedBox(height: 12),
          CampusField(
            'Description (optional)',
            child: TextFormField(
              controller: _description,
              enabled: !_busy,
              minLines: 2,
              maxLines: 4,
              maxLength: 1500,
              decoration: const InputDecoration(
                hintText: 'Add context for this paper',
              ),
            ),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _permission,
            onChanged: _busy
                ? null
                : (value) => setState(() => _permission = value ?? false),
            title: const Text('I have permission to share this paper.'),
          ),
          FilledButton(
            onPressed: _busy ? null : _upload,
            child: Text(_busy ? 'Uploading…' : 'Upload paper'),
          ),
        ],
      ),
    ),
  );
}
