const animeGlassOpacityMin = 0.0;
const animeGlassOpacityMax = 0.8;
const animeGlassOpacityDefault = 0.20;
const animeBlurMin = 0.0;
const animeBlurMax = 12.0;
const animeBlurDefault = 5.0;

/// 动漫主题的透明度与模糊偏好。
class AnimePreferences {
  const AnimePreferences({
    this.glassOpacity = animeGlassOpacityDefault,
    this.blur = animeBlurDefault,
  });

  final double glassOpacity;
  final double blur;

  static double _clampOpacity(double value) =>
      value.clamp(animeGlassOpacityMin, animeGlassOpacityMax).toDouble();

  static double _clampBlur(double value) =>
      value.clamp(animeBlurMin, animeBlurMax).toDouble();

  static double _read(Object? raw, double fallback, double min, double max) =>
      raw is num && raw.isFinite
      ? raw.toDouble().clamp(min, max).toDouble()
      : fallback;

  static bool _isValid(Object? raw, double min, double max) =>
      raw is num && raw.isFinite && raw >= min && raw <= max;

  AnimePreferences copyWith({double? glassOpacity, double? blur}) =>
      AnimePreferences(
        glassOpacity: glassOpacity == null
            ? this.glassOpacity
            : _clampOpacity(glassOpacity),
        blur: blur == null ? this.blur : _clampBlur(blur),
      );

  factory AnimePreferences.fromJson(Map<String, dynamic> json) =>
      AnimePreferences(
        glassOpacity: _read(
          json['glassOpacity'],
          animeGlassOpacityDefault,
          animeGlassOpacityMin,
          animeGlassOpacityMax,
        ),
        blur: _read(json['blur'], animeBlurDefault, animeBlurMin, animeBlurMax),
      );

  Map<String, Object?> toJson() => {'glassOpacity': glassOpacity, 'blur': blur};

  static bool isValidBackupJson(Object? raw) {
    if (raw is! Map) return false;
    if (raw.containsKey('glassOpacity') &&
        !_isValid(
          raw['glassOpacity'],
          animeGlassOpacityMin,
          animeGlassOpacityMax,
        )) {
      return false;
    }
    if (raw.containsKey('blur') &&
        !_isValid(raw['blur'], animeBlurMin, animeBlurMax)) {
      return false;
    }
    return true;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnimePreferences &&
          glassOpacity == other.glassOpacity &&
          blur == other.blur;

  @override
  int get hashCode => Object.hash(glassOpacity, blur);
}
