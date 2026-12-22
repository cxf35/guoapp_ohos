import 'package:duanju_app/anime_preferences.dart';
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
      expect(
        anime.extension<AppGlassTheme>()!.opacity,
        animeGlassOpacityDefault,
      );
      expect(anime.extension<AppGlassTheme>()!.blur, animeBlurDefault);
      expect(anime.scaffoldBackgroundColor, Colors.transparent);
      expect(anime.appBarTheme.backgroundColor, Colors.transparent);
    },
  );

  test('anime glass opacity and blur preferences clamp and serialize', () {
    const prefs = AnimePreferences(glassOpacity: 0.35, blur: 8.5);
    final restored = AnimePreferences.fromJson(prefs.toJson());
    expect(restored, prefs);

    final clamped = const AnimePreferences().copyWith(
      glassOpacity: 9,
      blur: -3,
    );
    expect(clamped.glassOpacity, animeGlassOpacityMax);
    expect(clamped.blur, animeBlurMin);
    expect(AnimePreferences.isValidBackupJson(prefs.toJson()), isTrue);
    expect(AnimePreferences.isValidBackupJson({'glassOpacity': -1}), isFalse);

    final anime = AppTheme.build(
      Colors.orange,
      Brightness.light,
      television: false,
      anime: true,
      animeOpacity: prefs.glassOpacity,
      animeBlur: prefs.blur,
    );
    final style = anime.extension<AppGlassTheme>()!;
    expect(style.opacity, prefs.glassOpacity);
    expect(style.blur, prefs.blur);
  });
}
