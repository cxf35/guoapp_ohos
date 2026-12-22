import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 动漫主题下的透明玻璃容器；其他主题直接返回原控件。
class AnimeGlass extends StatelessWidget {
  const AnimeGlass({
    super.key,
    required this.child,
    this.radius = 0,
    this.blur = 18,
    this.color,
    this.showBorder = true,
  });

  final Widget child;
  final double radius;
  final double blur;
  final Color? color;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    if (!AppGlassTheme.of(context)) return child;
    final borderRadius = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(
          sigmaX: blur,
          sigmaY: blur,
          tileMode: ui.TileMode.clamp,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color ?? Colors.white.withValues(alpha: .46),
            borderRadius: borderRadius,
            border: showBorder
                ? Border.all(color: Colors.white.withValues(alpha: .58))
                : null,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// 动漫主题下的全宽玻璃顶栏/标题栏。
class AnimeGlassBar extends StatelessWidget {
  const AnimeGlassBar({
    super.key,
    required this.child,
    this.blur = 20,
    this.color,
  });

  final Widget child;
  final double blur;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (!AppGlassTheme.of(context)) return child;
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(
          sigmaX: blur,
          sigmaY: blur,
          tileMode: ui.TileMode.clamp,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color ?? Colors.white.withValues(alpha: .34),
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withValues(alpha: .58),
                width: 1,
              ),
            ),
          ),
          child: child,
        ),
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
