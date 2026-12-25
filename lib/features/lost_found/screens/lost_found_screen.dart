import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/campus_time.dart';
import '../../../core/widgets/campus_widgets.dart';
import '../../auth/services/campus_session.dart';
import '../../auth/widgets/require_sign_in.dart';
import '../models/lost_item.dart';
import '../services/lost_found_service.dart';
import '../widgets/lost_image.dart';
import 'lost_item_form.dart';

class LostFoundScreen extends StatefulWidget {
  const LostFoundScreen({super.key});
  @override
  State<LostFoundScreen> createState() => _LostFoundScreenState();
}

class _LostFoundScreenState extends State<LostFoundScreen> {
  late final _service = LostFoundService(context.read<CampusSession>().client);
  late Future<List<LostItem>> _items = _load();
  final _search = TextEditingController();
  String? _category;
  String? _type;

  Future<List<LostItem>> _load() =>
      _service.browse(search: _search.text, category: _category, type: _type);

  Future<void> _refresh() async {
    setState(() => _items = _load());
    try {
      await _items;
    } catch (_) {}
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    if (!await requireSignIn(
          context,
          'Sign in to post a lost or found item.',
        ) ||
        !mounted) {
      return;
    }
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => LostItemForm(service: _service)),
    );
    if (saved == true && mounted) await _refresh();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _items,
    builder: (context, snapshot) => CampusBody(
      onRefresh: _refresh,
      footer: FilledButton(onPressed: _post, child: const Text('Report item')),
      children: [
        const SectionTitle('Lost & found', large: true),
        TextField(
          controller: _search,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _refresh(),
          decoration: InputDecoration(
            hintText: 'Search items',
            prefixIcon: IconButton(
              icon: const Icon(Icons.search),
              tooltip: 'Search items',
              onPressed: _refresh,
            ),
            suffixIcon: PopupMenuButton<String>(
              tooltip: 'Filter by category',
              icon: Icon(
                _category == null ? Icons.tune : Icons.filter_alt_outlined,
              ),
              onSelected: (category) {
                _category = category.isEmpty ? null : category;
                _refresh();
              },
              itemBuilder: (_) => [
                for (final category in ['', ...lostCategories])
                  CheckedPopupMenuItem(
                    value: category,
                    checked: (_category ?? '') == category,
                    child: Text(category.isEmpty ? 'All categories' : category),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        CampusSegments<String?>(
          options: const {null: 'All', 'Lost': 'Lost', 'Found': 'Found'},
          value: _type,
          onChanged: (type) {
            _type = type;
            _refresh();
          },
        ),
        const SizedBox(height: 14),
        if (snapshot.connectionState != ConnectionState.done)
          const CampusProgress()
        else if (snapshot.hasError)
          CampusError(onRetry: _refresh)
        else if (snapshot.data!.isEmpty)
          const CampusState(
            icon: Icons.search_off_outlined,
            title: 'No items found',
            message: 'Try a different search or post an item.',
          )
        else
          for (final item in snapshot.data!)
            Padding(
              key: ValueKey(item.id),
              padding: const EdgeInsets.only(bottom: 9),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () async {
                    await Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            LostItemScreen(service: _service, initial: item),
                      ),
                    );
                    if (mounted) await _refresh();
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      spacing: 12,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LostImage(
                          path: item.imagePath,
                          service: _service,
                          width: 84,
                          height: 74,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 4,
                            children: [
                              Text(
                                item.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              CampusMeta(Icons.place_outlined, item.location),
                              CampusMeta(
                                Icons.access_time,
                                campusEventDate(item.postedAt),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: ValuePill(
                            item.isResolved ? 'Resolved' : item.type,
                            warning: item.type == 'Lost' && !item.isResolved,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      ],
    ),
  );
}

class LostItemScreen extends StatefulWidget {
  const LostItemScreen({
    super.key,
    required this.service,
    required this.initial,
  });
  final LostFoundService service;
  final LostItem initial;
  @override
  State<LostItemScreen> createState() => _LostItemScreenState();
}

class _LostItemScreenState extends State<LostItemScreen> {
  late Future<LostItem?> _item = Future.value(widget.initial);
  bool _busy = false;

  void _refresh() =>
      setState(() => _item = widget.service.item(widget.initial.id));

  Future<void> _showContact(LostItem item) async {
    if (!await requireSignIn(
          context,
          'Sign in to see the poster’s contact details.',
        ) ||
        !mounted) {
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Contact poster'),
        content: FutureBuilder(
          future: widget.service.contact(item.id),
          builder: (_, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const CampusProgress();
            }
            if (snapshot.hasError) {
              return const Text(
                'Could not load the contact. Please try again.',
              );
            }
            return SelectableText(
              snapshot.data ?? 'No contact is available for this item.',
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Future<void> _change(LostItem item, {required bool remove}) async {
    if (remove &&
        !await confirmAction(
          context,
          title: 'Delete this listing?',
          message: 'Your post and its contact details will be removed.',
          action: 'Delete',
        )) {
      return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      if (remove) {
        await widget.service.delete(item);
        if (mounted) Navigator.pop(context);
      } else {
        await widget.service.resolve(item.id);
        if (mounted) _refresh();
      }
    } catch (error) {
      if (mounted) showMessage(context, failureMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: detailBar('Item details'),
    body: FutureBuilder(
      future: _item,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done &&
            !snapshot.hasData) {
          return const CampusProgress();
        }
        if (snapshot.hasError) {
          return CampusBody(children: [CampusError(onRetry: _refresh)]);
        }
        final item = snapshot.data;
        if (item == null) {
          return const CampusBody(
            children: [
              CampusState(
                icon: Icons.inventory_2_outlined,
                title: 'Item no longer available',
              ),
            ],
          );
        }
        final own = context.watch<CampusSession>().userId == item.owner;
        return CampusBody(
          children: [
            if (item.imagePath != null)
              AspectRatio(
                aspectRatio: 1.28,
                child: LostImage(path: item.imagePath, service: widget.service),
              ),
            SectionTitle(
              item.title,
              large: true,
              trailing: ValuePill(
                item.isResolved ? 'Resolved' : item.type,
                warning: item.type == 'Lost' && !item.isResolved,
              ),
            ),
            CampusMeta(Icons.place_outlined, item.location),
            const SizedBox(height: 8),
            CampusMeta(Icons.access_time, campusEventDate(item.postedAt)),
            const Divider(height: 26),
            const Text(
              'Description',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(item.description),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => _showContact(item),
              child: const Text('Contact poster'),
            ),
            if (own) ...[
              OutlinedButton(
                onPressed: _busy
                    ? null
                    : () async {
                        final saved = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LostItemForm(
                              service: widget.service,
                              item: item,
                            ),
                          ),
                        );
                        if (saved == true && mounted) _refresh();
                      },
                child: const Text('Edit listing'),
              ),
              if (!item.isResolved)
                OutlinedButton(
                  onPressed: _busy ? null : () => _change(item, remove: false),
                  child: const Text('Mark as resolved'),
                ),
              TextButton(
                onPressed: _busy ? null : () => _change(item, remove: true),
                child: const Text('Delete listing'),
              ),
            ],
          ],
        );
      },
    ),
  );
}
