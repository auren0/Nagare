import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_icons/simple_icons.dart';

/// Brand logo and color per source name, the one exception to Fluent icons.
/// Sources without a logo get a globe.
const sourceBrands = <String, (IconData, Color)>{
  'YouTube': (SimpleIcons.youtube, SimpleIconColors.youtube),
  'TikTok': (SimpleIcons.tiktok, SimpleIconColors.tiktok),
  'Instagram': (SimpleIcons.instagram, SimpleIconColors.instagram),
  'Pinterest': (SimpleIcons.pinterest, SimpleIconColors.pinterest),
  'X': (SimpleIcons.x, SimpleIconColors.x),
  'Facebook': (SimpleIcons.facebook, SimpleIconColors.facebook),
  'Reddit': (SimpleIcons.reddit, SimpleIconColors.reddit),
  'Twitch': (SimpleIcons.twitch, SimpleIconColors.twitch),
  'Vimeo': (SimpleIcons.vimeo, SimpleIconColors.vimeo),
  'SoundCloud': (SimpleIcons.soundcloud, SimpleIconColors.soundcloud),
  'VK': (SimpleIcons.vk, SimpleIconColors.vk),
  'OK': (SimpleIcons.odnoklassniki, SimpleIconColors.odnoklassniki),
  'Dailymotion': (SimpleIcons.dailymotion, SimpleIconColors.dailymotion),
  'Bilibili': (SimpleIcons.bilibili, SimpleIconColors.bilibili),
  'Bandcamp': (SimpleIcons.bandcamp, SimpleIconColors.bandcamp),
  'Mixcloud': (SimpleIcons.mixcloud, SimpleIconColors.mixcloud),
  'Tumblr': (SimpleIcons.tumblr, SimpleIconColors.tumblr),
  'Snapchat': (SimpleIcons.snapchat, SimpleIconColors.snapchat),
  'Telegram': (SimpleIcons.telegram, SimpleIconColors.telegram),
  'Kick': (SimpleIcons.kick, SimpleIconColors.kick),
};

class SourceLogo extends StatelessWidget {
  const SourceLogo(this.source, {super.key, this.size = 18});

  final String source;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brand = sourceBrands[source];
    if (brand == null) {
      return Icon(
        FluentIcons.globe_24_regular,
        size: size,
        color: scheme.onSurfaceVariant,
      );
    }
    final (icon, color) = brand;
    // Black logos on a dark theme (or yellow on a light one) would vanish.
    final a = color.computeLuminance() + 0.05;
    final b = scheme.surface.computeLuminance() + 0.05;
    final visible = (a > b ? a / b : b / a) >= 2.2;
    return Icon(icon, size: size, color: visible ? color : scheme.onSurface);
  }
}

/// A line of text that starts with the logo of [source].
class SourceText extends StatelessWidget {
  const SourceText(
    this.source,
    this.text, {
    super.key,
    this.style,
    this.maxLines,
  });

  final String? source;
  final String text;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final line = Text(
      text,
      style: style,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
    final source = this.source;
    if (source == null) return line;
    // The logo sits in the middle of the first line, however big the font is.
    final font = DefaultTextStyle.of(context).style.merge(style);
    final height = MediaQuery.textScalerOf(context)
        .scale((font.fontSize ?? 14) * (font.height ?? 1.4));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: height,
          child: Center(child: SourceLogo(source, size: 14)),
        ),
        const SizedBox(width: 8),
        Flexible(child: line),
      ],
    );
  }
}
