import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 动漫主题下的透明玻璃容器；其他主题直接返回原控件。
class AnimeGlass extends StatelessWidget {
  const AnimeGlass({
    super.key,
    required this.child,
    this.radius = 0,
    this.blur,
    this.color,
    this.showBorder = true,
  });

  final Widget child;
  final double radius;
  final double? blur;
  final Color? color;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final style = AppGlassTheme.styleOf(context);
    if (!style.enabled) return child;
    final borderRadius = BorderRadius.circular(radius);
    final sigma = (blur ?? style.blur).clamp(0.0, 40.0);
    final fill =
        color ??
        Colors.white.withValues(alpha: (style.opacity * .40).clamp(0.0, 0.90));
    final content = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: borderRadius,
        border: showBorder
            ? Border.all(color: Colors.white.withValues(alpha: .58))
            : null,
      ),
      child: child,
    );
    return ClipRRect(
      borderRadius: borderRadius,
      child: sigma <= 0
          ? content
          : BackdropFilter(
              filter: ui.ImageFilter.blur(
                sigmaX: sigma,
                sigmaY: sigma,
                tileMode: ui.TileMode.clamp,
              ),
              child: content,
            ),
    );
  }
}

/// 动漫主题下的全宽玻璃顶栏/标题栏。
class AnimeGlassBar extends StatelessWidget {
  const AnimeGlassBar({super.key, required this.child, this.blur, this.color});

  final Widget child;
  final double? blur;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = AppGlassTheme.styleOf(context);
    if (!style.enabled) return child;
    final sigma = (blur ?? style.blur * 2.8).clamp(0.0, 56.0);
    final fill =
        color ??
        Colors.white.withValues(alpha: (style.opacity * .80).clamp(0.0, 0.90));
    final content = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withValues(alpha: .58),
            width: 1,
          ),
        ),
      ),
      child: child,
    );
    return ClipRect(
      child: sigma <= 0
          ? content
          : BackdropFilter(
              filter: ui.ImageFilter.blur(
                sigmaX: sigma,
                sigmaY: sigma,
                tileMode: ui.TileMode.clamp,
              ),
              child: content,
            ),
    );
  }
}

/// 给 Material AppBar 套一层动漫玻璃背景；浅色 / 深色主题保持原样。
class AnimeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AnimeAppBar(this.bar, {super.key});

  final AppBar bar;

  @override
  Size get preferredSize => bar.preferredSize;

  @override
  Widget build(BuildContext context) {
    if (!AppGlassTheme.of(context)) return bar;
    return Stack(
      children: [
        const Positioned.fill(child: AnimeGlassBar(child: SizedBox.expand())),
        bar,
      ],
    );
  }
}
