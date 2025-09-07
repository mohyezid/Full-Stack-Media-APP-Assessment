import 'package:flutter/material.dart';

class ThemeConstants {
  // Colors
  static const Color primaryColor = Color(0xFF4CAF50);
  static const Color backgroundColor = Color(0xFF1A1A1A);
  static const Color surfaceColor = Color(0xFF2A2A2A);
  static const Color cardColor = Color(0xFF2A2A2A);
  static const Color textColor = Colors.white;
  static const Color textPrimaryColor = Colors.white;
  static const Color textSecondaryColor = Colors.grey;
  static const Color secondaryTextColor = Colors.grey;
  static const Color borderColor = Color(0xFF404040);
  static const Color errorColor = Colors.red;
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFF9800);
  static const Color infoColor = Color(0xFF2196F3);

  // Media Type Colors
  static const Color imageColor = Color(0xFF4CAF50);
  static const Color videoColor = Color(0xFF2196F3);
  static const Color audioColor = Color(0xFFFF9800);

  // Spacing (with different naming conventions)
  static const double spacingXS = 2.0;
  static const double spacingS = 4.0;
  static const double spacingM = 8.0;
  static const double spacingL = 16.0;
  static const double spacingXL = 24.0;
  static const double spacingXXL = 32.0;

  // Legacy spacing names for backward compatibility
  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing20 = 20.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;
  static const double spacing40 = 40.0;
  static const double spacing48 = 48.0;
  static const double spacing64 = 64.0;

  // Padding (as EdgeInsets)
  static const EdgeInsets paddingSmallInsets = EdgeInsets.all(8.0);
  static const EdgeInsets paddingMediumInsets = EdgeInsets.all(16.0);
  static const EdgeInsets paddingLargeInsets = EdgeInsets.all(24.0);

  // Padding (as double values)
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;

  // Border Radius (with different naming conventions)
  static const double borderRadiusMedium = 8.0;
  static const double borderRadiusLarge = 12.0;

  // Legacy border radius names
  static const double borderRadius8 = 8.0;
  static const double borderRadius12 = 12.0;
  static const double borderRadius16 = 16.0;
  static const double borderRadius20 = 20.0;
  static const double borderRadius24 = 24.0;

  // Icon Sizes
  static const double iconSizeSmall = 16.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 32.0;
  static const double iconSizeXLarge = 48.0;

  // Font Sizes
  static const double fontSizeSmall = 12.0;
  static const double fontSizeMedium = 14.0;
  static const double fontSizeLarge = 16.0;
  static const double fontSizeXLarge = 18.0;
  static const double fontSizeXXLarge = 20.0;
  static const double fontSizeTitle = 24.0;
  static const double fontSizeHeading = 28.0;

  // Text Styles (with different naming conventions)
  static const TextStyle titleStyle = TextStyle(
    fontSize: fontSizeTitle,
    fontWeight: FontWeight.bold,
    color: textColor,
  );

  static const TextStyle headingMedium = TextStyle(
    fontSize: fontSizeXLarge,
    fontWeight: FontWeight.bold,
    color: textColor,
  );

  static const TextStyle headingStyle = TextStyle(
    fontSize: fontSizeHeading,
    fontWeight: FontWeight.bold,
    color: textColor,
  );

  static const TextStyle bodyStyle = TextStyle(
    fontSize: fontSizeMedium,
    color: textColor,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: fontSizeMedium,
    color: textColor,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: fontSizeSmall,
    color: textColor,
  );

  static const TextStyle captionStyle = TextStyle(
    fontSize: fontSizeSmall,
    color: secondaryTextColor,
  );

  static const TextStyle buttonStyle = TextStyle(
    fontSize: fontSizeLarge,
    fontWeight: FontWeight.w600,
    color: textColor,
  );

  // Button Styles
  static ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: primaryColor,
    foregroundColor: textColor,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius12),
    ),
    padding: const EdgeInsets.symmetric(
      horizontal: spacing24,
      vertical: spacing16,
    ),
  );

  static ButtonStyle secondaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: surfaceColor,
    foregroundColor: textColor,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius12),
    ),
    padding: const EdgeInsets.symmetric(
      horizontal: spacing24,
      vertical: spacing16,
    ),
  );

  // Input Decoration
  static InputDecoration inputDecoration({
    required String hintText,
    IconData? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: secondaryTextColor),
      prefixIcon:
          prefixIcon != null
              ? Icon(prefixIcon, color: secondaryTextColor)
              : null,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: surfaceColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.all(spacing16),
    );
  }

  // Card Decoration
  static BoxDecoration cardDecoration({
    Color? color,
    double? borderRadius,
    List<BoxShadow>? boxShadow,
  }) {
    return BoxDecoration(
      color: color ?? cardColor,
      borderRadius: BorderRadius.circular(borderRadius ?? borderRadius12),
      boxShadow: boxShadow,
    );
  }

  // Container Decoration
  static BoxDecoration containerDecoration({
    Color? color,
    double? borderRadius,
    Border? border,
  }) {
    return BoxDecoration(
      color: color ?? surfaceColor,
      borderRadius: BorderRadius.circular(borderRadius ?? borderRadius12),
      border: border,
    );
  }

  // Animation Durations
  static const Duration animationDurationFast = Duration(milliseconds: 150);
  static const Duration animationDurationMedium = Duration(milliseconds: 300);
  static const Duration animationDurationSlow = Duration(milliseconds: 500);

  // Elevation
  static const double elevationLow = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationHigh = 8.0;
}
