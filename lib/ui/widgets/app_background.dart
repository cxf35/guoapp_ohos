import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 全应用统一的背景图，位于所有页面与弹层的最底层。
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  static const asset = 'assets/images/app_background.jpg';
  final Widget child;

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
        RepaintBoundary(
          child: Image.asset(
            asset,
            fit: BoxFit.cover,
            alignment: const Alignment(0, -0.08),
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
        ColoredBox(color: scrim),
        child,
      ],
    );
  }
}
