import 'package:duanju_app/ui/settings/appearance_settings.dart';
import 'package:duanju_app/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('theme mode choices are light, dark and anime only', () {
    expect(themeModes.keys.toList(), ['light', 'dark', 'anime']);
  });

  test(
    'light/dark keep opaque surface, anime enables glass and art background',
    () {
      final light = AppTheme.build(
        Colors.orange,
        Brightness.light,
        television: false,
      );
      final dark = AppTheme.build(
        Colors.orange,
        Brightness.dark,
        television: false,
      );
      final anime = AppTheme.build(
        Colors.orange,
        Brightness.light,
        television: false,
        anime: true,
      );

      expect(light.extension<AppGlassTheme>()!.enabled, isFalse);
      expect(dark.extension<AppGlassTheme>()!.enabled, isFalse);
      expect(light.scaffoldBackgroundColor, light.colorScheme.surface);
      expect(dark.scaffoldBackgroundColor, dark.colorScheme.surface);

      expect(anime.extension<AppGlassTheme>()!.enabled, isTrue);
      expect(anime.scaffoldBackgroundColor, Colors.transparent);
      expect(anime.appBarTheme.backgroundColor, Colors.transparent);
    },
  );
}
