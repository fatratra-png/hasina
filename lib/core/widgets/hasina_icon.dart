import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Icons bundled in `assets/icons/`: Papicons (MIT) plus HASINA's own
/// icons drawn in the same style (book, expand, music, skipNext,
/// skipPrevious).
enum HasinaIcons {
  accessibility,
  add,
  bell,
  book,
  bookmark,
  calendar,
  check,
  chevronLeft('chevron-left'),
  chevronRight('chevron-right'),
  clock,
  copy,
  cross,
  expand,
  font,
  gears,
  globe,
  heart,
  home,
  list,
  moon,
  music,
  pause,
  pen,
  play,
  search,
  share('upload'),
  skipNext('skip-next'),
  skipPrevious('skip-previous'),
  sun,
  trash,
  volume;

  const HasinaIcons([this._file]);

  final String? _file;

  String get asset => 'assets/icons/${_file ?? name}.svg';
}

/// Draws a [HasinaIcons] like [Icon]: it follows the ambient [IconTheme]
/// (size and color), so it works inside NavigationBar, buttons and lists.
class HasinaIcon extends StatelessWidget {
  const HasinaIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final HasinaIcons icon;
  final double? size;
  final Color? color;

  /// Only for icons without a visible text label next to them.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    final svg = SvgPicture.asset(
      icon.asset,
      width: s,
      height: s,
      colorFilter: ColorFilter.mode(
        color ?? theme.color ?? Theme.of(context).colorScheme.onSurface,
        BlendMode.srcIn,
      ),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: svg)
        : Semantics(label: semanticLabel, image: true, child: svg);
  }
}
