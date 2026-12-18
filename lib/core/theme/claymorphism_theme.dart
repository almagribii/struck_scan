import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ClaymorphismTheme {
  static const Color baseColor = Color(0xFFE0E5EC);
  static const Color lightShadow = Color(0xFFFFFFFF);
  static const Color darkShadow = Color(0xFFA3B1C6);
  static const Color accentColor = Color(0xFF4ECDC4);
  static const Color accentDark = Color(0xFF3DBDB5);
  static const Color errorColor = Color(0xFFFF6B6B);
  static const Color warningColor = Color(0xFFFFBE0B);
  static const Color successColor = Color(0xFF06D6A0);
  static const Color textPrimary = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFF636E72);
  static const Color textOnAccent = Colors.white;

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: baseColor,
      fontFamily: GoogleFonts.inter().fontFamily,
      colorScheme: ColorScheme.light(
        primary: accentColor,
        onPrimary: textOnAccent,
        secondary: accentDark,
        onSecondary: textOnAccent,
        error: errorColor,
        onError: Colors.white,
        surface: baseColor,
        onSurface: textPrimary,
        outline: darkShadow.withValues(alpha: 0.3),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: baseColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        iconTheme: IconThemeData(color: textPrimary),
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: baseColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentColor,
          foregroundColor: textOnAccent,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accentColor,
          side: BorderSide(color: accentColor, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: baseColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: _clayInputBorder(),
        enabledBorder: _clayInputBorder(),
        focusedBorder: _clayInputBorder(
          highlightColor: accentColor,
          shadowColor: accentColor.withValues(alpha: 0.3),
        ),
        errorBorder: _clayInputBorder(
          highlightColor: errorColor,
          shadowColor: errorColor.withValues(alpha: 0.3),
        ),
        focusedErrorBorder: _clayInputBorder(
          highlightColor: errorColor,
          shadowColor: errorColor.withValues(alpha: 0.3),
        ),
        labelStyle: GoogleFonts.inter(
          color: textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        hintStyle: GoogleFonts.inter(
          color: textSecondary.withValues(alpha: 0.6),
          fontSize: 14,
        ),
        errorStyle: GoogleFonts.inter(
          color: errorColor,
          fontSize: 12,
        ),
        floatingLabelStyle: GoogleFonts.inter(
          color: accentColor,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: baseColor,
        selectedColor: accentColor.withValues(alpha: 0.2),
        checkmarkColor: accentColor,
        labelStyle: GoogleFonts.inter(
          color: textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: darkShadow.withValues(alpha: 0.2)),
        ),
        elevation: 0,
        pressElevation: 0,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accentColor,
        foregroundColor: textOnAccent,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        extendedPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: baseColor,
        selectedItemColor: accentColor,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: baseColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        titleTextStyle: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        contentTextStyle: GoogleFonts.inter(
          fontSize: 16,
          color: textPrimary,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: baseColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        modalBackgroundColor: baseColor,
      ),
      dividerTheme: DividerThemeData(
        color: darkShadow.withValues(alpha: 0.15),
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        titleTextStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        subtitleTextStyle: GoogleFonts.inter(
          fontSize: 14,
          color: textSecondary,
        ),
        leadingAndTrailingTextStyle: GoogleFonts.inter(
          fontSize: 14,
          color: textSecondary,
        ),
        iconColor: textSecondary,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: textPrimary,
        contentTextStyle: GoogleFonts.inter(color: Colors.white, fontSize: 14),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actionTextColor: accentColor,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: accentColor,
        unselectedLabelColor: textSecondary,
        indicatorColor: accentColor,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accentColor,
        linearTrackColor: darkShadow.withValues(alpha: 0.2),
        circularTrackColor: darkShadow.withValues(alpha: 0.2),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accentColor;
          return darkShadow;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accentColor.withValues(alpha: 0.3);
          return darkShadow.withValues(alpha: 0.3);
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accentColor;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(textOnAccent),
        side: BorderSide(color: darkShadow, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accentColor;
          return darkShadow;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accentColor,
        inactiveTrackColor: darkShadow.withValues(alpha: 0.3),
        thumbColor: accentColor,
        overlayColor: accentColor.withValues(alpha: 0.2),
        valueIndicatorColor: accentColor,
        valueIndicatorTextStyle: GoogleFonts.inter(color: textOnAccent, fontSize: 12),
      ),
    );
  }

  static BoxShadow get clayShadowLight => BoxShadow(
        color: lightShadow,
        offset: const Offset(-6, -6),
        blurRadius: 12,
        spreadRadius: 1,
      );

  static BoxShadow get clayShadowDark => BoxShadow(
        color: darkShadow,
        offset: const Offset(6, 6),
        blurRadius: 12,
        spreadRadius: 1,
      );

  static List<BoxShadow> get clayShadows => [clayShadowLight, clayShadowDark];

  static BoxDecoration clayContainerDecoration({
    Color? color,
    BorderRadius? borderRadius,
    bool pressed = false,
  }) {
    final bgColor = color ?? baseColor;
    final radius = borderRadius ?? BorderRadius.circular(24);

    if (pressed) {
      return BoxDecoration(
        color: bgColor,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: darkShadow,
            offset: const Offset(3, 3),
            blurRadius: 6,
            spreadRadius: 0,
          ),
          BoxShadow(
            color: lightShadow,
            offset: const Offset(-3, -3),
            blurRadius: 6,
            spreadRadius: 0,
          ),
        ],
      );
    }

    return BoxDecoration(
      color: bgColor,
      borderRadius: radius,
      boxShadow: clayShadows,
    );
  }

  static BoxDecoration clayCardDecoration({
    Color? color,
    BorderRadius? borderRadius,
  }) {
    return clayContainerDecoration(
      color: color,
      borderRadius: borderRadius ?? BorderRadius.circular(24),
    );
  }

  static BoxDecoration clayButtonDecoration({
    Color? color,
    BorderRadius? borderRadius,
    bool pressed = false,
  }) {
    final bgColor = color ?? accentColor;
    final radius = borderRadius ?? BorderRadius.circular(16);

    if (pressed) {
      return BoxDecoration(
        color: bgColor,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: accentDark.withValues(alpha: 0.5),
            offset: const Offset(2, 2),
            blurRadius: 4,
            spreadRadius: 0,
          ),
          BoxShadow(
            color: accentColor.withValues(alpha: 0.3),
            offset: const Offset(-2, -2),
            blurRadius: 4,
            spreadRadius: 0,
          ),
        ],
      );
    }

    return BoxDecoration(
      color: bgColor,
      borderRadius: radius,
      boxShadow: [
        BoxShadow(
          color: lightShadow,
          offset: const Offset(-3, -3),
          blurRadius: 6,
          spreadRadius: 0,
        ),
        BoxShadow(
          color: darkShadow.withValues(alpha: 0.3),
          offset: const Offset(3, 3),
          blurRadius: 6,
          spreadRadius: 0,
        ),
      ],
    );
  }

  static OutlineInputBorder _clayInputBorder({
    Color? highlightColor,
    Color? shadowColor,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(
        color: highlightColor ?? darkShadow.withValues(alpha: 0.15),
        width: 1.5,
      ),
    );
  }
}

extension ClaymorphismExtension on Widget {
  Widget clayContainer({
    Color? color,
    BorderRadius? borderRadius,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    bool pressed = false,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      padding: padding,
      margin: margin,
      decoration: ClaymorphismTheme.clayContainerDecoration(
        color: color,
        borderRadius: borderRadius,
        pressed: pressed,
      ),
      child: this,
    );
  }

  Widget clayCard({
    Color? color,
    BorderRadius? borderRadius,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      padding: padding,
      margin: margin,
      decoration: ClaymorphismTheme.clayCardDecoration(
        color: color,
        borderRadius: borderRadius,
      ),
      child: this,
    );
  }

  Widget clayButton({
    Color? color,
    BorderRadius? borderRadius,
    EdgeInsetsGeometry? padding,
    VoidCallback? onPressed,
    VoidCallback? onLongPress,
  }) {
    return _ClayButton(
      color: color,
      borderRadius: borderRadius,
      padding: padding,
      onPressed: onPressed,
      onLongPress: onLongPress,
      child: this,
    );
  }
}

class _ClayButton extends StatefulWidget {
  final Widget child;
  final Color? color;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;

  const _ClayButton({
    required this.child,
    this.color,
    this.borderRadius,
    this.padding,
    this.onPressed,
    this.onLongPress,
  });

  @override
  State<_ClayButton> createState() => _ClayButtonState();
}

class _ClayButtonState extends State<_ClayButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onPressed?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      onLongPress: widget.onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        padding: widget.padding,
        decoration: ClaymorphismTheme.clayButtonDecoration(
          color: widget.color,
          borderRadius: widget.borderRadius,
          pressed: _pressed,
        ),
        child: widget.child,
      ),
    );
  }
}