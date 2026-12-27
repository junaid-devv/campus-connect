import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../core/utils/campus_time.dart';
import '../../../core/widgets/campus_widgets.dart';
import '../models/lost_item.dart';
import '../services/lost_found_service.dart';

class LostItemForm extends StatefulWidget {
  const LostItemForm({super.key, required this.service, this.item});
  final LostFoundService service;
  final LostItem? item;

  @override
  State<LostItemForm> createState() => _LostItemFormState();
}

class _LostItemFormState extends State<LostItemForm> {
  final _key = GlobalKey<FormState>();
  late final _id = widget.item?.id ?? const Uuid().v4();
  late final _title = TextEditingController(text: widget.item?.title);
  late final _location = TextEditingController(text: widget.item?.location);
  late final _description = TextEditingController(
    text: widget.item?.description,
  );
  final _contact = TextEditingController();
  late String _type = widget.item?.type ?? 'Lost';
  late String _category = widget.item?.category ?? lostCategories.last;
  late DateTime _date = widget.item?.date ?? campusNow();
  late Future<void> _contactLoad = _loadContact();
  Uint8List? _image;
  String? _mime;
  String? _imageName;
  String? _newImagePath;
  bool _clearPhoto = false;
  bool _busy = false;

  Future<void> _loadContact() async {
    final item = widget.item;
    if (item == null) return;
    final previous = await widget.service.contact(item.id);
    if (mounted) _contact.text = previous ?? '';
  }

  @override
  void dispose() {
    for (final controller in [_title, _location, _description, _contact]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final chosen = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateUtils.dateOnly(campusNow()),
    );
    if (chosen != null && mounted) setState(() => _date = chosen);
  }

  Future<void> _choosePhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (picked == null || !mounted) return;
      if (await picked.length() > 5 * 1024 * 1024) {
        throw const CampusFailure('Choose an image under 5 MB.');
      }
      final data = await picked.readAsBytes();
      final mime = _imageMime(data);
      if (mime == null) {
        throw const CampusFailure('Choose a JPEG, PNG or WebP image.');
      }
      if (!mounted) return;
      final oldNewPath = _newImagePath;
      setState(() {
        _image = data;
        _mime = mime;
        _imageName = picked.name;
        _newImagePath = null;
        _clearPhoto = false;
      });
      await widget.service.removeUnlinkedImage(oldNewPath);
    } catch (error) {
      if (mounted) showMessage(context, failureMessage(error));
    }
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      if (_image != null && _newImagePath == null) {
        final extension = _mime == 'image/jpeg'
            ? 'jpg'
            : _mime!.split('/').last;
        _newImagePath = await widget.service.uploadImage(
          _image!,
          extension,
          _mime!,
        );
      }
      await widget.service.save(
        id: _id,
        title: _title.text.trim(),
        description: _description.text.trim(),
        type: _type,
        category: _category,
        location: _location.text.trim(),
        date: _date,
        contact: _contact.text.trim(),
        imagePath: _clearPhoto ? null : _newImagePath ?? widget.item?.imagePath,
        previousImage: widget.item?.imagePath,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) showMessage(context, failureMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: detailBar(widget.item == null ? 'Report item' : 'Edit listing'),
    body: FutureBuilder(
      future: _contactLoad,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const CampusProgress();
        }
        if (snapshot.hasError) {
          return CampusBody(
            children: [
              CampusError(
                onRetry: () => setState(() => _contactLoad = _loadContact()),
              ),
            ],
          );
        }
        return Form(
          key: _key,
          child: CampusBody(
            children: [
              CampusSegments<String>(
                options: const {'Lost': 'Lost', 'Found': 'Found'},
                value: _type,
                onChanged: (type) {
                  if (!_busy) setState(() => _type = type);
                },
              ),
              const SizedBox(height: 12),
              if (_image != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    _image!,
                    height: 128,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              CampusFileButton(
                onPressed: _busy ? null : _choosePhoto,
                icon: Icons.photo_camera_outlined,
                label: _imageName ?? 'Add photo',
                height: 85,
              ),
              if (!_clearPhoto &&
                  (_image != null || widget.item?.imagePath != null))
                TextButton(
                  onPressed: _busy
                      ? null
                      : () async {
                          final uploaded = _newImagePath;
                          setState(() {
                            _image = null;
                            _imageName = null;
                            _newImagePath = null;
                            _clearPhoto = true;
                          });
                          await widget.service.removeUnlinkedImage(uploaded);
                        },
                  child: const Text('Remove photo'),
                ),
              const SizedBox(height: 10),
              CampusField(
                'Item name',
                child: TextFormField(
                  controller: _title,
                  maxLength: 120,
                  decoration: const InputDecoration(counterText: ''),
                  validator: (value) => requiredText(value, min: 3),
                ),
              ),
              const SizedBox(height: 12),
              CampusField(
                'Category',
                child: DropdownButtonFormField<String>(
                  value: _category,
                  items: lostCategories
                      .map(
                        (item) =>
                            DropdownMenuItem(value: item, child: Text(item)),
                      )
                      .toList(),
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _category = value!),
                ),
              ),
              const SizedBox(height: 12),
              CampusField(
                'Location',
                child: TextFormField(
                  controller: _location,
                  maxLength: 150,
                  decoration: const InputDecoration(counterText: ''),
                  validator: (value) => requiredText(value, min: 2),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _busy ? null : _chooseDate,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  'Item date · ${DateFormat('d MMM yyyy').format(_date)}',
                ),
              ),
              const SizedBox(height: 12),
              CampusField(
                'Description',
                child: TextFormField(
                  controller: _description,
                  maxLength: 2000,
                  minLines: 2,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'Describe the item',
                  ),
                  validator: (value) => requiredText(value, min: 5),
                ),
              ),
              CampusField(
                'Contact details',
                child: TextFormField(
                  controller: _contact,
                  maxLength: 150,
                  decoration: const InputDecoration(
                    hintText: 'Email address or phone number',
                    helperText: 'Visible to signed-in students only.',
                    counterText: '',
                  ),
                  validator: (value) => requiredText(value, min: 5),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: Text(
                  _busy
                      ? 'Saving…'
                      : widget.item == null
                      ? 'Submit report'
                      : 'Save changes',
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

String? _imageMime(Uint8List bytes) {
  if (bytes.length < 12) return null;
  if (bytes[0] == 255 && bytes[1] == 216 && bytes[2] == 255) {
    return 'image/jpeg';
  }
  if (bytes[0] == 137 && String.fromCharCodes(bytes.sublist(1, 4)) == 'PNG') {
    return 'image/png';
  }
  if (String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
      String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
    return 'image/webp';
  }
  return null;
}
