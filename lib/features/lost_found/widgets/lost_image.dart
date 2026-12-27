import 'package:flutter/material.dart';

import '../../../core/theme/campus_theme.dart';
import '../services/lost_found_service.dart';

class LostImage extends StatefulWidget {
  const LostImage({
    super.key,
    required this.path,
    required this.service,
    this.height = 66,
    this.width = 72,
  });
  final String? path;
  final LostFoundService service;
  final double height;
  final double width;

  @override
  State<LostImage> createState() => _LostImageState();
}

class _LostImageState extends State<LostImage> {
  Future<String>? _url;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant LostImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) _load();
  }

  void _load() {
    final path = widget.path;
    _url = path == null ? null : widget.service.imageUrl(path);
  }

  @override
  Widget build(BuildContext context) {
    const fallback = ColoredBox(
      color: campusMint,
      child: Center(child: Icon(Icons.inventory_2_outlined, color: campusTeal)),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: FutureBuilder<String>(
          future: _url,
          builder: (context, snapshot) {
            final url = snapshot.data;
            return url == null
                ? fallback
                : Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => fallback,
                  );
          },
        ),
      ),
    );
  }
}
