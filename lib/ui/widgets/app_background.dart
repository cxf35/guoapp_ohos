import 'dart:io';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 全应用统一的背景图，位于所有页面与弹层的最底层。
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child, this.backgroundPath});

  static const asset = 'assets/images/app_background.jpg';
  final Widget child;

  /// 动漫主题下用户自定义的背景图路径；为空或不可读时回退到内置图。
  final String? backgroundPath;

  static Widget image(
    String? customPath, {
    Alignment alignment = const Alignment(0, -0.08),
  }) {
    Widget fallback() => Image.asset(
      asset,
      fit: BoxFit.cover,
      alignment: alignment,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    final path = customPath;
    if (path == null || path.isEmpty) return fallback();
    final file = File(path);
    if (!file.existsSync()) return fallback();
    return Image.file(
      file,
      fit: BoxFit.cover,
      alignment: alignment,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) => fallback(),
      key: ValueKey(path),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final style = AppGlassTheme.styleOf(context);
    final scrim = dark
        ? Colors.black.withValues(alpha: 0.48)
        : Colors.white.withValues(alpha: (style.opacity * .20).clamp(0.0, .30));
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(child: image(backgroundPath)),
        ColoredBox(color: scrim),
        child,
      ],
    );
  }
}
