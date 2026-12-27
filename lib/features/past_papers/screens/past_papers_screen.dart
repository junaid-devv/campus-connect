import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/campus_theme.dart';
import '../../../core/widgets/campus_widgets.dart';
import '../../auth/services/campus_session.dart';
import '../../auth/widgets/require_sign_in.dart';
import '../models/past_paper.dart';
import '../services/past_papers_service.dart';
import 'paper_upload_screen.dart';

class PastPapersScreen extends StatefulWidget {
  const PastPapersScreen({super.key});
  @override
  State<PastPapersScreen> createState() => _PastPapersScreenState();
}

class _PastPapersScreenState extends State<PastPapersScreen> {
  late final _service = PastPapersService(context.read<CampusSession>().client);
  late Future<({List<PastPaper> published, List<PastPaper> unfinished})> _list =
      _load();
  final _search = TextEditingController();
  int? _semester;
  String? _exam;
  String? _subject;

  Future<({List<PastPaper> published, List<PastPaper> unfinished})>
  _load() async {
    final published = await _service.browse(_search.text, _semester, _exam);
    return (published: published, unfinished: await _service.unfinished());
  }

  Future<void> _refresh() async {
    setState(() {
      _subject = null;
      _list = _load();
    });
    try {
      await _list;
    } catch (_) {}
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _upload() async {
    if (!await requireSignIn(context, 'Sign in to upload a past paper.') ||
        !mounted) {
      return;
    }
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PaperUploadScreen(service: _service)),
    );
    if (mounted) await _refresh();
  }

  Widget _tile(PastPaper paper) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
        onTap: () async {
          await Navigator.push<void>(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  PaperDetailsScreen(service: _service, paper: paper),
            ),
          );
          if (mounted) await _refresh();
        },
        leading: const Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Icon(
              Icons.insert_drive_file_outlined,
              size: 40,
              color: campusMuted,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0xFFAA2B24),
                borderRadius: BorderRadius.all(Radius.circular(2)),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                child: Text(
                  'PDF',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        title: Text(
          paper.subject,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        subtitle: Text('${paper.year} · ${paper.exam}'),
        trailing: const Icon(Icons.chevron_right),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _list,
    builder: (context, snapshot) => CampusBody(
      onRefresh: _refresh,
      children: [
        SectionTitle(
          'Past papers',
          large: true,
          trailing: FilledButton.icon(
            onPressed: _upload,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            icon: const Icon(Icons.file_upload_outlined, size: 18),
            label: const Text('Upload paper'),
          ),
        ),
        TextField(
          controller: _search,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _refresh(),
          decoration: InputDecoration(
            hintText: 'Search subject or teacher',
            prefixIcon: IconButton(
              tooltip: 'Search papers',
              onPressed: _refresh,
              icon: const Icon(Icons.search),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                value: _semester,
                isExpanded: true,
                hint: const Text('Semester'),
                items: [
                  const DropdownMenuItem(value: 0, child: Text('All')),
                  for (var i = 1; i <= 12; i++)
                    DropdownMenuItem(value: i, child: Text('$i')),
                ],
                onChanged: (value) {
                  _semester = value == 0 ? null : value;
                  _refresh();
                },
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: DropdownButtonFormField<String>(
                key: ValueKey(_subject),
                value: _subject,
                hint: const Text('Subject'),
                isExpanded: true,
                onChanged: snapshot.hasData
                    ? (subject) => setState(
                        () => _subject = subject == '' ? null : subject,
                      )
                    : null,
                items: [
                  const DropdownMenuItem(
                    value: '',
                    child: Text('All subjects'),
                  ),
                  for (final subject in {
                    for (final paper
                        in snapshot.data?.published ?? <PastPaper>[])
                      paper.subject,
                  })
                    DropdownMenuItem(
                      value: subject,
                      child: Text(subject, overflow: TextOverflow.ellipsis),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _exam,
                isExpanded: true,
                hint: const Text('Exam'),
                items: ['All', ...examTypes]
                    .map(
                      (exam) =>
                          DropdownMenuItem(value: exam, child: Text(exam)),
                    )
                    .toList(),
                onChanged: (value) {
                  _exam = value == 'All' ? null : value;
                  _refresh();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (snapshot.connectionState != ConnectionState.done)
          const CampusProgress()
        else if (snapshot.hasError)
          CampusError(onRetry: _refresh)
        else ...[
          if (snapshot.data!.published.isEmpty)
            const CampusState(
              icon: Icons.description_outlined,
              title: 'No papers found',
              message: 'Try a different search or upload a PDF you may share.',
            ),
          for (final paper in snapshot.data!.published)
            if (_subject == null || paper.subject == _subject) _tile(paper),
          if (snapshot.data!.unfinished.isNotEmpty) ...[
            const SectionTitle('My unfinished uploads'),
            for (final paper in snapshot.data!.unfinished) _tile(paper),
          ],
        ],
      ],
    ),
  );
}

class PaperDetailsScreen extends StatefulWidget {
  const PaperDetailsScreen({
    super.key,
    required this.service,
    required this.paper,
  });
  final PastPapersService service;
  final PastPaper paper;

  @override
  State<PaperDetailsScreen> createState() => _PaperDetailsScreenState();
}

class _PaperDetailsScreenState extends State<PaperDetailsScreen> {
  bool _busy = false;

  Future<void> _download() async {
    if (!await requireSignIn(context, 'Sign in to access the PDF.') ||
        !mounted) {
      return;
    }
    setState(() => _busy = true);
    try {
      final data = await widget.service.download(widget.paper);
      if (!mounted) return;
      final name = widget.paper.code.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      final location = await FilePicker.saveFile(
        dialogTitle: 'Save past paper',
        fileName: '$name-${widget.paper.year}.pdf',
        bytes: data,
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (mounted && (kIsWeb || location != null)) {
        showMessage(context, kIsWeb ? 'PDF download started.' : 'PDF saved.');
      }
    } catch (error) {
      if (mounted) showMessage(context, failureMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    if (!await confirmAction(
          context,
          title: 'Delete this paper?',
          message: 'The PDF and its listing will be removed.',
          action: 'Delete',
        ) ||
        !mounted) {
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.service.delete(widget.paper);
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) showMessage(context, failureMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final paper = widget.paper;
    final own = context.watch<CampusSession>().userId == paper.owner;
    final sample = paper.description.startsWith('Sample practice paper');
    return Scaffold(
      appBar: detailBar('Paper details'),
      body: CampusBody(
        children: [
          SectionTitle(paper.subject, large: true),
          Text(
            '${paper.exam} · ${paper.year}',
            style: const TextStyle(color: campusMuted),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: CampusMeta(Icons.person_outline, paper.teacher)),
              Expanded(
                child: CampusMeta(
                  Icons.school_outlined,
                  'Semester ${paper.semester}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Card(
            color: Colors.white,
            elevation: 1,
            child: Container(
              constraints: const BoxConstraints(minHeight: 345),
              padding: const EdgeInsets.all(19),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    spacing: 10,
                    children: [
                      const CampusLogo(size: 34),
                      Expanded(
                        child: Text(
                          sample ? 'Campus Connect' : 'Paper summary',
                          style: const TextStyle(
                            fontFamily: 'Georgia',
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, color: Color(0xFFB8BAC0)),
                  Text(
                    '${paper.code} · ${paper.subject}',
                    style: const TextStyle(
                      fontFamily: 'Georgia',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${paper.exam} · ${paper.year}',
                    style: const TextStyle(fontFamily: 'Georgia', fontSize: 13),
                  ),
                  const Divider(height: 22, color: Color(0xFFB8BAC0)),
                  Text(
                    paper.description.isEmpty
                        ? 'Open the PDF to read the full paper.'
                        : paper.description,
                    style: const TextStyle(fontFamily: 'Georgia', height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (paper.published)
            FilledButton.icon(
              onPressed: _busy ? null : _download,
              icon: const Icon(Icons.download_outlined),
              label: Text(_busy ? 'Please wait…' : 'Download PDF'),
            )
          else
            const CampusState(
              icon: Icons.pending_actions,
              title: 'Unfinished upload',
              message: 'You can remove this draft and upload the paper again.',
            ),
          if (own)
            TextButton(
              onPressed: _busy ? null : _delete,
              child: const Text('Delete paper'),
            ),
        ],
      ),
    );
  }
}
