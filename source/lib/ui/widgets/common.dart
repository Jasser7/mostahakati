import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: 'PlexArabic',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: dark ? Palette.darkMuted : Palette.muted,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.color});

  final Widget child;
  final EdgeInsets padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? (dark ? Palette.darkSurface : Palette.surface),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dark ? Palette.darkLine : Palette.line),
      ),
      child: child,
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.value, required this.label, required this.color, this.icon});

  final String value;
  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Panel(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontFamily: 'PlexArabic',
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: color)),
                ),
                if (icon != null) ...[
                  const SizedBox(width: 4),
                  Icon(icon, size: 14, color: color),
                ],
              ],
            ),
            const SizedBox(height: 2),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill({super.key, required this.text, required this.color, this.icon});

  final String text;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 3),
          ],
          Text(text,
              style: TextStyle(
                  fontFamily: 'PlexArabic', fontSize: 11, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}

/// A thin bar showing how much of a gig has been paid.
class PaidBar extends StatelessWidget {
  const PaidBar({super.key, required this.value, required this.color, this.height = 6});

  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1).toDouble(),
        minHeight: height,
        backgroundColor: dark ? Palette.darkLine : Palette.line,
        valueColor: AlwaysStoppedAnimation(color),
      ),
    );
  }
}

/// Bars for a short series, used for the monthly chart.
class BarStrip extends StatelessWidget {
  const BarStrip({
    super.key,
    required this.values,
    required this.labels,
    required this.color,
    this.height = 76,
    this.highlightLast = true,
  });

  final List<int> values;
  final List<String> labels;
  final Color color;
  final double height;
  final bool highlightLast;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final peak = values.isEmpty ? 1 : values.reduce(math.max);
    final safePeak = peak < 1 ? 1 : peak;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var index = 0; index < values.length; index++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: height,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: (values[index] / safePeak).clamp(0.02, 1).toDouble(),
                        child: Container(
                          decoration: BoxDecoration(
                            color: values[index] == 0
                                ? (dark ? Palette.darkLine : Palette.line)
                                : (highlightLast && index == values.length - 1
                                    ? color
                                    : color.withValues(alpha: 0.55)),
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(labels[index],
                      maxLines: 1,
                      style: TextStyle(
                          fontFamily: 'PlexArabic',
                          fontSize: 9.5,
                          color: dark ? Palette.darkMuted : Palette.muted)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final muted = dark ? Palette.darkMuted : Palette.muted;
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: dark ? Palette.darkSurface : Palette.surface,
                shape: BoxShape.circle,
                border: Border.all(color: dark ? Palette.darkLine : Palette.line),
              ),
              child: Icon(icon, size: 26, color: muted),
            ),
            const SizedBox(height: 14),
            Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 5),
            Text(body, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: muted)),
          ],
        ),
      ),
    );
  }
}
