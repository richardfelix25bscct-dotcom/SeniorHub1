abstract final class AppConstants {
  static const appName = 'SeniorHub';
  static const appTagline = 'Daily care & wellness companion';
  static const defaultProfileId = 'default_senior';
  static const emergencyFallbackNumber = '911';

  // Generous touch target & spacing tokens designed for senior accessibility.
  static const double minTouchTarget = 56;
  static const double minIconTarget = 52;
  static const double cardRadius = 20;
  static const double heroRadius = 24;
  static const double screenPaddingH = 20;
  static const double sectionGap = 24;

  static const double minTextScale = 1.0;
  static const double maxTextScale = 1.5;
  static const double textScaleStep = 0.1;
  static const List<double> textScaleOptions = [1.0, 1.15, 1.3];

  static String textScaleLabel(double scale) {
    final pct = (scale * 100).round();
    if (scale <= 1.02) return 'Standard ($pct%)';
    if (scale <= 1.2) return 'Large ($pct%)';
    if (scale <= 1.38) return 'Extra Large ($pct%)';
    return 'Maximum ($pct%)';
  }
}
