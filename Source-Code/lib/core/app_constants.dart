abstract final class AppConstants {
  static const appName = 'SeniorHub';
  static const appTagline = 'Daily care & wellness companion';
  static const defaultProfileId = 'default_senior';
  static const emergencyFallbackNumber = '911';

  static const double minTouchTarget = 52;
  static const double cardRadius = 20;
  static const double heroRadius = 24;
  static const double screenPaddingH = 20;
  static const double sectionGap = 24;

  static const List<double> textScaleOptions = [1.0, 1.15, 1.3];

  static String textScaleLabel(double scale) => switch (scale) {
        1.0 => 'Standard',
        1.15 => 'Large',
        1.3 => 'Extra Large',
        _ => '${scale}x',
      };
}
