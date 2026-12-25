import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/motion.dart';
import '../../../app/widgets/source_logo.dart';
import '../../../core/models/media.dart';
import '../../../l10n/app_localizations.dart';

/// Audio/video chips, a divider, then one chip per site.
class FilterBar extends StatelessWidget {
  const FilterBar({
    super.key,
    required this.kind,
    required this.source,
    required this.sources,
    this.images = false,
    this.files = false,
    required this.onKind,
    required this.onSource,
  });

  final MediaKind? kind;
  final String? source;
  final List<String> sources;

  /// The library has pictures, so they get a chip.
  final bool images;

  /// The same for other files.
  final bool files;
  final ValueChanged<MediaKind?> onKind;
  final ValueChanged<String?> onSource;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget chip(
      String label,
      Widget avatar,
      bool selected,
      ValueChanged<bool> onSelected,
    ) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: _Chip(
        label: label,
        avatar: avatar,
        selected: selected,
        onSelected: onSelected,
      ),
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
      child: Row(
        children: [
          for (final (value, label, icon) in [
            (MediaKind.audio, l10n.audio, FluentIcons.music_note_2_20_regular),
            (MediaKind.video, l10n.video, FluentIcons.video_20_regular),
            if (images)
              (MediaKind.image, l10n.images, FluentIcons.image_20_regular),
            if (files)
              (MediaKind.file, l10n.files, FluentIcons.document_20_regular),
          ])
            chip(
              label,
              Icon(icon, size: 18),
              kind == value,
              (on) => onKind(on ? value : null),
            ),
          if (sources.isNotEmpty) ...[
            const SizedBox(height: 24, child: VerticalDivider(width: 12)),
            const SizedBox(width: 8),
            for (final name in sources)
              chip(
                name,
                SourceLogo(name),
                source == name,
                (on) => onSource(on ? name : null),
              ),
          ],
        ],
      ),
    );
  }
}

/// A [FilterChip] that rounds off and gains a check mark when chosen, and
/// gives way a little under the finger.
class _Chip extends StatefulWidget {
  const _Chip({
    required this.label,
    required this.avatar,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final Widget avatar;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  State<_Chip> createState() => _ChipState();
}

class _ChipState extends State<_Chip> {
  var _pressed = false;

  void _press(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    final duration = motion(context, 200);
    final animation = AnimationStyle(
      duration: duration,
      reverseDuration: duration,
    );
    return Listener(
      onPointerDown: (_) => _press(true),
      onPointerUp: (_) => _press(false),
      onPointerCancel: (_) => _press(false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1,
        duration: motion(context, 100),
        curve: Curves.easeOut,
        child: TweenAnimationBuilder(
          tween: Tween<double>(end: widget.selected ? 1 : 0),
          duration: duration,
          curve: Curves.easeInOutCubic,
          builder: (context, value, _) => FilterChip(
            avatar: widget.avatar,
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.label),
                // Widens with the mark, so nothing jumps.
                if (value > 0)
                  ClipRect(
                    child: Align(
                      widthFactor: value,
                      child: Opacity(
                        opacity: value,
                        child: const Padding(
                          padding: EdgeInsetsDirectional.only(start: 6),
                          child: Icon(
                            FluentIcons.checkmark_16_filled,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8 + 12 * value),
            ),
            // The logo stays; the mark comes after the name.
            showCheckmark: false,
            chipAnimationStyle: ChipAnimationStyle(
              selectAnimation: animation,
              enableAnimation: animation,
            ),
            selected: widget.selected,
            onSelected: widget.onSelected,
          ),
        ),
      ),
    );
  }
}
