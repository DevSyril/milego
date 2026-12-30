import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'milego_colors.dart';
import 'milego_icons.dart';
import 'motion.dart';

/// Rounded corners, from the smallest element to the largest.
abstract final class Radii {
  static const box = 9.0;
  static const innerField = 14.0;
  static const chip = 16.0;
  static const choice = 18.0;
  static const button = 20.0;
  static const envelope = 22.0;
  static const card = 24.0;
  static const panel = 32.0;
  static const flood = 36.0;
}

/// The styles Material has no name for.
@immutable
final class MilegoText extends ThemeExtension<MilegoText> {
  const MilegoText({
    required this.dateL,
    required this.dateWithYear,
    required this.amountM,
    required this.digit,
    required this.logo,
  });

  /// The date on the home screen.
  final TextStyle dateL;

  /// The same, when it has to give the year.
  final TextStyle dateWithYear;
  final TextStyle amountM;

  /// A key of the amount pad.
  final TextStyle digit;
  final TextStyle logo;

  static MilegoText of(BuildContext context) =>
      Theme.of(context).extension<MilegoText>() ??
      _extraText(MilegoColors.light);

  @override
  MilegoText copyWith() => this;

  @override
  MilegoText lerp(MilegoText? other, double t) =>
      other == null || t < .5 ? this : other;
}

extension MilegoTextOf on BuildContext {
  TextTheme get text => Theme.of(this).textTheme;
  MilegoText get moreText => MilegoText.of(this);
}

/// Outfit has narrow word spaces: a tight headline needs them wider.
TextStyle _style(
  double size,
  double height,
  FontWeight weight, {
  required Color color,
  double tracking = 0,
  double wordGap = 0,
  bool figures = true,
}) => TextStyle(
  fontFamily: 'Outfit',
  fontSize: size,
  height: height / size,
  fontWeight: weight,
  letterSpacing: tracking * size,
  wordSpacing: wordGap * size,
  color: color,
  leadingDistribution: TextLeadingDistribution.even,
  // Digits share one width, so amounts line up and do not jump.
  fontFeatures: figures ? const [FontFeature.tabularFigures()] : null,
);

const _regular = FontWeight.w400;
const _medium = FontWeight.w500;
const _semiBold = FontWeight.w600;
const _bold = FontWeight.w700;

TextTheme _textTheme(MilegoColors c) {
  final ink = c.ink;
  return TextTheme(
    displayLarge: _style(
      72,
      72,
      _bold,
      color: ink,
      tracking: -.02,
      wordGap: .04,
      figures: false, //
    ),
    displayMedium: _style(64, 64, _bold, color: ink),
    displaySmall: _style(48, 50, _bold, color: ink),
    headlineLarge: _style(
      41,
      45,
      _bold,
      color: ink,
      tracking: -.012,
      wordGap: .06,
      figures: false, //
    ),
    headlineMedium: _style(
      34,
      38,
      _bold,
      color: ink,
      tracking: -.01,
      wordGap: .05,
      figures: false, //
    ),
    headlineSmall: _style(
      28,
      33,
      _bold,
      color: ink,
      tracking: -.008,
      wordGap: .04, //
    ),
    titleLarge: _style(
      22,
      27,
      _bold,
      color: ink,
      tracking: -.005,
      wordGap: .03, //
    ),
    titleMedium: _style(20, 24, _bold, color: ink),
    titleSmall: _style(19, 24, _semiBold, color: ink, figures: false),
    labelLarge: _style(17, 22, _semiBold, color: ink),
    bodyLarge: _style(16, 23, _regular, color: ink),
    bodyMedium: _style(15, 21, _regular, color: c.softInk),
    bodySmall: _style(13.5, 18, _medium, color: c.softInk, tracking: .01),
    labelMedium: _style(12.5, 16, _medium, color: c.softInk, figures: false),
    labelSmall: _style(12.5, 16, _medium, color: c.softInk),
  );
}

MilegoText _extraText(MilegoColors c) => MilegoText(
  dateL: _style(
    60,
    60,
    _bold,
    color: c.ink,
    tracking: -.02,
    wordGap: .04,
    figures: false, //
  ),
  dateWithYear: _style(
    44,
    50,
    _bold,
    color: c.ink,
    tracking: -.015,
    wordGap: .04,
    figures: false, //
  ),
  amountM: _style(26, 30, _bold, color: c.ink),
  digit: _style(30, 36, _medium, color: c.ink),
  logo: _style(23, 28, _bold, color: c.ink, tracking: -.02, figures: false),
);

ColorScheme _scheme(MilegoColors c) => ColorScheme(
  brightness: c.brightness,
  primary: c.action,
  onPrimary: c.onAction,
  primaryContainer: c.mint,
  onPrimaryContainer: c.onMint,
  secondary: c.action,
  onSecondary: c.onAction,
  secondaryContainer: c.mint,
  onSecondaryContainer: c.onMint,
  tertiary: c.action,
  onTertiary: c.onAction,
  tertiaryContainer: c.lilac,
  onTertiaryContainer: c.tintInk,
  error: c.error,
  onError: c.onError,
  errorContainer: c.surface,
  onErrorContainer: c.error,
  surface: c.ground,
  onSurface: c.ink,
  onSurfaceVariant: c.softInk,
  surfaceDim: c.ground,
  surfaceBright: c.surface,
  surfaceContainerLowest: c.surface,
  surfaceContainerLow: c.surface,
  surfaceContainer: c.surface,
  surfaceContainerHigh: c.surface,
  surfaceContainerHighest: c.sunken,
  outline: c.control,
  outlineVariant: c.sunken,
  shadow: Colors.transparent,
  scrim: MilegoColors.shade,
  inverseSurface: c.message,
  onInverseSurface: c.onMessage,
  inversePrimary: c.messageAction,
  surfaceTint: Colors.transparent,
);

/// A button that shrinks a little under the finger. Its face is drawn here:
/// Material would leave its own at full size.
ButtonStyle buttonStyle(
  MilegoColors c, {
  required Color face,
  required Color on,
  double minHeight = 56,
  double radius = Radii.button,
  EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
    horizontal: 22,
    vertical: 10,
  ),
  Color? disabledFace,
  Color? disabledOn,
}) {
  final off = disabledFace ?? c.sunken;
  final corners = BorderRadius.circular(radius);
  return ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(64, minHeight)),
    padding: WidgetStatePropertyAll(padding),
    elevation: const WidgetStatePropertyAll(0),
    shadowColor: const WidgetStatePropertyAll(Colors.transparent),
    backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
    overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    splashFactory: NoSplash.splashFactory,
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.disabled) ? disabledOn ?? c.softInk : on,
    ),
    iconSize: const WidgetStatePropertyAll(20),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: corners),
    ),
    side: _focusRing(c),
    textStyle: WidgetStatePropertyAll(_textTheme(c).labelLarge),
    backgroundBuilder: (context, states, child) {
      final isPressed = states.contains(WidgetState.pressed);
      final isOff = states.contains(WidgetState.disabled);
      return AnimatedScale(
        scale: isPressed ? .97 : 1,
        duration: Motion.of(context, isPressed ? Motion.press : Motion.release),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: Motion.of(context, Motion.short),
          decoration: BoxDecoration(
            color: isOff
                ? off
                : isPressed
                ? Color.alphaBlend(on.withValues(alpha: .08), face)
                : face,
            borderRadius: corners,
          ),
          child: child,
        ),
      );
    },
  );
}

/// For a keyboard: 2 thick, 2 away from the button.
WidgetStateProperty<BorderSide?> _focusRing(MilegoColors c) =>
    WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.focused) &&
              FocusManager.instance.highlightMode ==
                  FocusHighlightMode.traditional
          ? BorderSide(color: c.ink, width: 2, strokeAlign: 3)
          : BorderSide.none,
    );

/// The secondary button.
ButtonStyle softButtonStyle(MilegoColors c) =>
    buttonStyle(c, face: c.mint, on: c.onMint, minHeight: 52);

/// The one button that destroys something.
ButtonStyle dangerButtonStyle(MilegoColors c) =>
    buttonStyle(c, face: c.error, on: c.onError);

/// The main button over the green flood.
ButtonStyle floodButtonStyle() => buttonStyle(
  MilegoColors.light,
  face: MilegoColors.onPalm,
  on: MilegoColors.palm,
  disabledFace: const Color(0x33FFFFFF),
  disabledOn: MilegoColors.softOnPalm,
);

/// The bars of the phone, for what is drawn behind them.
SystemUiOverlayStyle systemBars({
  required bool isTopDark,
  required bool isBottomDark,
}) {
  Brightness icons(bool isDark) => isDark ? Brightness.light : Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarBrightness: isTopDark ? Brightness.dark : Brightness.light,
    statusBarIconBrightness: icons(isTopDark),
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: icons(isBottomDark),
    systemNavigationBarContrastEnforced: false,
    systemStatusBarContrastEnforced: false,
  );
}

/// The edge of a field: its label stays inside, so the line has no gap.
class FieldBorder extends OutlineInputBorder {
  const FieldBorder({
    super.borderSide = BorderSide.none,
    super.borderRadius = const BorderRadius.all(Radius.circular(Radii.choice)),
  }) : super(gapPadding: 0);

  @override
  bool get isOutline => false;

  @override
  FieldBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) => FieldBorder(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
  );

  @override
  FieldBorder scale(double t) => FieldBorder(
    borderSide: borderSide.scale(t),
    borderRadius: borderRadius * t,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is FieldBorder
      ? FieldBorder(
          borderSide: BorderSide.lerp(a.borderSide, borderSide, t),
          borderRadius: BorderRadius.lerp(a.borderRadius, borderRadius, t)!,
        )
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is FieldBorder ? b.lerpFrom(this, t) : super.lerpTo(b, t);

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) {
    if (borderSide.style == BorderStyle.none) return;
    super.paint(canvas, rect, textDirection: textDirection);
  }
}

InputDecorationThemeData _fields(MilegoColors c, TextTheme text) {
  FieldBorder border([Color? color]) => FieldBorder(
    borderSide: color == null
        ? BorderSide.none
        : BorderSide(color: color, width: 2),
  );
  final label = text.bodyLarge!.copyWith(color: c.softInk);
  return InputDecorationThemeData(
    filled: true,
    fillColor: c.surface,
    hoverColor: Colors.transparent,
    contentPadding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
    border: border(),
    enabledBorder: border(),
    disabledBorder: border(),
    focusedBorder: border(c.action),
    errorBorder: border(c.error),
    focusedErrorBorder: border(c.error),
    labelStyle: label,
    // Material shrinks a floating label to 75 %.
    floatingLabelStyle: WidgetStateTextStyle.resolveWith(
      (states) => text.bodySmall!.copyWith(
        fontSize: text.bodySmall!.fontSize! / .75,
        color: states.contains(WidgetState.error)
            ? c.error
            : states.contains(WidgetState.focused)
            ? c.action
            : c.softInk,
      ),
    ),
    hintStyle: label,
    suffixStyle: text.bodyLarge!.copyWith(
      color: c.softInk,
      fontWeight: _medium,
    ),
    helperStyle: text.bodyMedium,
    helperMaxLines: 3,
    errorStyle: text.bodyMedium!.copyWith(color: c.error),
    errorMaxLines: 3,
    counterStyle: text.bodySmall,
    suffixIconColor: c.softInk,
  );
}

/// A field without a box, over a thin line.
InputDecoration lineDecoration(BuildContext context, String label) {
  final c = context.colors;
  UnderlineInputBorder line(Color color, double width) => UnderlineInputBorder(
    borderSide: BorderSide(color: color, width: width),
  );
  return InputDecoration(
    labelText: label,
    filled: false,
    contentPadding: const EdgeInsets.symmetric(vertical: 10),
    enabledBorder: line(c.sunken, 1.5),
    focusedBorder: line(c.action, 2),
  );
}

RoundedRectangleBorder _rounded(double radius) =>
    RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.dark
      ? MilegoColors.dark
      : MilegoColors.light;
  final text = _textTheme(c);
  final main = buttonStyle(c, face: c.action, on: c.onAction);
  final plain = buttonStyle(
    c,
    face: Colors.transparent,
    disabledFace: Colors.transparent,
    on: c.action,
    minHeight: 48,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
  );
  WidgetStateProperty<T> on<T>(WidgetState state, T yes, T no) =>
      WidgetStateProperty.resolveWith((s) => s.contains(state) ? yes : no);

  return ThemeData(
    colorScheme: _scheme(c),
    brightness: brightness,
    fontFamily: 'Outfit',
    textTheme: text,
    extensions: [c, _extraText(c)],
    scaffoldBackgroundColor: c.ground,
    canvasColor: c.surface,
    splashFactory: NoSplash.splashFactory,
    splashColor: Colors.transparent,
    highlightColor: c.ink.withValues(alpha: .08),
    hoverColor: c.ink.withValues(alpha: .04),
    focusColor: c.ink.withValues(alpha: .1),
    visualDensity: VisualDensity.standard,
    iconTheme: IconThemeData(color: c.ink, size: 24),
    appBarTheme: AppBarThemeData(
      toolbarHeight: 56,
      backgroundColor: c.ground,
      foregroundColor: c.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleSmall,
      systemOverlayStyle: systemBars(
        isTopDark: c.isDark,
        isBottomDark: c.isDark,
      ),
    ),
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => const Icon(MilegoIcons.arrowLeft),
      closeButtonIconBuilder: (_) => const Icon(MilegoIcons.x),
    ),
    filledButtonTheme: FilledButtonThemeData(style: main),
    outlinedButtonTheme: OutlinedButtonThemeData(style: softButtonStyle(c)),
    textButtonTheme: TextButtonThemeData(style: plain),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        iconSize: const WidgetStatePropertyAll(22),
        minimumSize: const WidgetStatePropertyAll(Size.square(48)),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? c.ink.withValues(alpha: .3)
              : c.ink,
        ),
        overlayColor: WidgetStatePropertyAll(c.ink.withValues(alpha: .08)),
        shape: const WidgetStatePropertyAll(CircleBorder()),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.action,
      foregroundColor: c.onAction,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      disabledElevation: 0,
      iconSize: 28,
      sizeConstraints: const BoxConstraints.tightFor(width: 68, height: 60),
      shape: _rounded(Radii.envelope),
      splashColor: c.onAction.withValues(alpha: .08),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      backgroundColor: c.surface,
      elevation: 0,
      indicatorColor: c.action,
      indicatorShape: const StadiumBorder(),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      iconTheme: on(
        WidgetState.selected,
        IconThemeData(size: 23, color: c.onAction),
        IconThemeData(size: 23, color: c.softInk),
      ),
      labelTextStyle: on(
        WidgetState.selected,
        text.labelMedium!.copyWith(color: c.ink, fontWeight: _semiBold),
        text.labelMedium!,
      ),
    ),
    inputDecorationTheme: _fields(c, text),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.action,
      selectionHandleColor: c.action,
      selectionColor: c.action.withValues(alpha: .24),
    ),
    chipTheme: ChipThemeData(
      showCheckmark: false,
      elevation: 0,
      pressElevation: 0,
      side: BorderSide.none,
      shape: _rounded(Radii.chip),
      color: on(WidgetState.selected, c.ink, c.surface),
      labelStyle: text.bodyLarge!.copyWith(
        fontWeight: _semiBold,
        color: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.ground : c.ink,
        ),
      ),
      labelPadding: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
    checkboxTheme: CheckboxThemeData(
      // Drawn 1.44 times larger: 26 wide, with corners of 9.
      shape: _rounded(Radii.box / checkboxScale),
      side: BorderSide(color: c.control, width: 2 / checkboxScale),
      fillColor: on(WidgetState.selected, c.action, Colors.transparent),
      checkColor: WidgetStatePropertyAll(c.onAction),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: on(WidgetState.selected, c.onAction, c.control),
      trackColor: on(WidgetState.selected, c.action, Colors.transparent),
      trackOutlineColor: on(WidgetState.selected, c.action, c.control),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: c.ink,
      textColor: c.ink,
      titleTextStyle: text.labelLarge,
      subtitleTextStyle: text.bodyMedium,
      minVerticalPadding: 12,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surface,
      elevation: 3,
      shadowColor: MilegoColors.shade.withValues(alpha: .4),
      shape: _rounded(Radii.button),
      labelTextStyle: WidgetStatePropertyAll(text.labelLarge),
      iconColor: c.softInk,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      elevation: 0,
      shape: _rounded(Radii.panel),
      titleTextStyle: text.headlineSmall,
      contentTextStyle: text.bodyLarge,
      actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      barrierColor: MilegoColors.shade.withValues(alpha: .4),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      modalBackgroundColor: c.surface,
      modalBarrierColor: MilegoColors.shade.withValues(alpha: .4),
      elevation: 0,
      modalElevation: 0,
      dragHandleColor: c.control,
      dragHandleSize: const Size(36, 4),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.panel)),
      ),
      clipBehavior: Clip.antiAlias,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.message,
      contentTextStyle: text.bodyMedium!.copyWith(color: c.onMessage),
      actionTextColor: c.messageAction,
      elevation: 0,
      shape: _rounded(Radii.choice),
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.action,
      linearTrackColor: c.sunken,
      linearMinHeight: 6,
      borderRadius: BorderRadius.circular(3),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: _rounded(Radii.panel),
      headerBackgroundColor: c.surface,
      headerForegroundColor: c.ink,
      headerHeadlineStyle: text.headlineSmall,
      headerHelpStyle: text.bodyMedium,
      weekdayStyle: text.bodySmall,
      dayStyle: text.bodyLarge,
      yearStyle: text.bodyLarge,
      dividerColor: c.sunken,
    ),
    dividerTheme: DividerThemeData(color: c.sunken, thickness: 1.5),
  );
}

/// Material only draws a box of 18.
const checkboxScale = 26 / 18;
