import 'package:flutter/material.dart';

import '../app_scope.dart';
import 'anime_glass.dart';

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.actions = const [],
    this.glass = true,
  });
  static const phoneHeight = 68.0;
  final String title;
  final List<Widget> actions;
  final bool glass;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppScope.formFactorOf(context) == FormFactor.phone
            ? 16
            : 32,
      ),
      child: SizedBox(
        height: AppScope.formFactorOf(context) == FormFactor.phone
            ? phoneHeight
            : 80,
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );
    return glass ? AnimeGlassBar(child: content) : content;
  }
}
