import 'package:flutter/material.dart';

import 'app_background.dart';

/// 动漫主题冷启动时的开屏动画：全屏展示当前动漫壁纸，缓慢拉近后淡出。
class AnimeSplash extends StatefulWidget {
  const AnimeSplash({
    super.key,
    required this.backgroundPath,
    required this.onFinished,
  });

  final String? backgroundPath;
  final VoidCallback onFinished;

  @override
  State<AnimeSplash> createState() => _AnimeSplashState();
}

class _AnimeSplashState extends State<AnimeSplash>
    with SingleTickerProviderStateMixin {
  static const _total = Duration(milliseconds: 1700);
  static const _fadeStart = .66;

  late final AnimationController _controller;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _total)
      ..addStatusListener((status) {
        if (status != AnimationStatus.completed || _finished) return;
        _finished = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onFinished();
        });
      });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final zoom = 1.08 - .08 * Curves.easeOutCubic.transform(t);
        final fadeT = ((t - _fadeStart) / (1 - _fadeStart)).clamp(0.0, 1.0);
        final opacity = 1 - Curves.easeInOut.transform(fadeT);
        return IgnorePointer(
          ignoring: opacity <= 0,
          child: Opacity(
            opacity: opacity,
            child: ColoredBox(
              color: Colors.black,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Transform.scale(
                    scale: zoom,
                    child: AppBackground.image(widget.backgroundPath),
                  ),
                  IgnorePointer(
                    child: ColoredBox(
                      color: Colors.black.withValues(alpha: .08),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
