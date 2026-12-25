import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/campus_theme.dart';

class CampusLogo extends StatelessWidget {
  const CampusLogo({super.key, this.size = 40});
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/campus-connect-logo.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    filterQuality: FilterQuality.high,
    semanticLabel: 'Campus Connect logo',
  );
}

class CampusWordmark extends StatelessWidget {
  const CampusWordmark({super.key});

  @override
  Widget build(BuildContext context) => const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      CampusLogo(),
      SizedBox(width: 8),
      Flexible(
        child: Text(
          'Campus Connect',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
    ],
  );
}

AppBar detailBar(String title, {Widget? action}) => AppBar(
  title: Text(title),
  actions: [
    if (action != null) action,
    const Padding(
      padding: EdgeInsets.only(right: 18),
      child: Center(child: CampusLogo(size: 33)),
    ),
  ],
);

class CampusBody extends StatelessWidget {
  const CampusBody({
    super.key,
    required this.children,
    this.onRefresh,
    this.footer,
  });
  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final content = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: children,
    );
    final scroll = onRefresh == null
        ? content
        : RefreshIndicator(onRefresh: onRefresh!, child: content);
    if (footer == null) return SafeArea(top: false, child: scroll);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: scroll),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
            child: footer!,
          ),
        ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing, this.large = false});
  final String text;
  final Widget? trailing;
  final bool large;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: large ? 28 : 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -.45,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    ),
  );
}

class CampusSegments<T> extends StatelessWidget {
  const CampusSegments({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 5,
    children: [
      for (final option in options.entries)
        Expanded(
          child: OutlinedButton(
            onPressed: () => onChanged(option.key),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 2),
              foregroundColor: value == option.key ? Colors.white : campusInk,
              backgroundColor: value == option.key ? campusTeal : campusSurface,
              side: BorderSide(
                color: value == option.key ? campusTeal : campusBorder,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(option.value, textAlign: TextAlign.center),
          ),
        ),
    ],
  );
}

class CampusMeta extends StatelessWidget {
  const CampusMeta(this.icon, this.text, {super.key, this.color = campusMuted});
  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      Icon(icon, size: 16, color: color),
      Expanded(
        child: Text(text, style: TextStyle(color: color, fontSize: 14)),
      ),
    ],
  );
}

class CampusField extends StatelessWidget {
  const CampusField(this.label, {super.key, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      ExcludeSemantics(
        child: Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      Semantics(label: label, child: child),
    ],
  );
}

class CampusFileButton extends StatelessWidget {
  const CampusFileButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    required this.height,
  });
  final VoidCallback? onPressed;
  final IconData icon;
  final String label;
  final double height;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _FileOutline(),
    child: TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: Size(0, height),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Icon(icon, size: 32),
          Text(label, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

class _FileOutline extends CustomPainter {
  const _FileOutline();

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(.5),
          const Radius.circular(11),
        ),
      );
    final stroke = Paint()
      ..color = const Color(0xFF929EAB)
      ..style = PaintingStyle.stroke;
    for (final side in outline.computeMetrics()) {
      for (double start = 0; start < side.length; start += 12) {
        canvas.drawPath(side.extractPath(start, start + 7), stroke);
      }
    }
  }

  @override
  bool shouldRepaint(_FileOutline oldDelegate) => false;
}

class CampusState extends StatelessWidget {
  const CampusState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          Icon(icon, size: 27, color: campusTeal),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (message != null) ...[
            const SizedBox(height: 4),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: campusMuted),
            ),
          ],
          if (action != null) ...[const SizedBox(height: 8), action!],
        ],
      ),
    ),
  );
}

class CampusProgress extends StatelessWidget {
  const CampusProgress({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(24),
    child: Center(child: CircularProgressIndicator()),
  );
}

class CampusError extends StatelessWidget {
  const CampusError({super.key, required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => CampusState(
    icon: Icons.cloud_off_outlined,
    title: 'Unable to load this right now',
    message: 'Check your connection and try again.',
    action: TextButton(onPressed: onRetry, child: const Text('Try again')),
  );
}

class CampusFailure implements Exception {
  const CampusFailure(this.message);
  final String message;
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

String failureMessage(Object error) {
  if (error is CampusFailure) return error.message;
  if (error is AuthException) return error.message;
  if (error is PostgrestException && error.code == '23505') {
    return 'A record already exists with those details.';
  }
  return 'Something went wrong. Check your connection and try again.';
}

String? requiredText(String? value, {int min = 1}) =>
    (value?.trim().length ?? 0) < min
    ? (min == 1 ? 'This field is required.' : 'Enter at least $min characters.')
    : null;

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

class ValuePill extends StatelessWidget {
  const ValuePill(this.value, {super.key, this.warning = false});
  final String value;
  final bool warning;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: warning ? const Color(0xFFFBE9E3) : campusMint,
      borderRadius: BorderRadius.circular(7),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Text(
        value,
        style: TextStyle(
          color: warning ? const Color(0xFF8A3B31) : campusDeepTeal,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
