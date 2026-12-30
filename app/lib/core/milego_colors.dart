import 'package:material_ui/material_ui.dart';

/// Every colour Milego draws, once per theme. The names in the design document
/// are given next to those that differ.
@immutable
final class MilegoColors extends ThemeExtension<MilegoColors> {
  const MilegoColors({
    required this.brightness,
    required this.ground,
    required this.surface,
    required this.paper,
    required this.sunken,
    required this.ink,
    required this.softInk,
    required this.action,
    required this.onAction,
    required this.mint,
    required this.onMint,
    required this.lilac,
    required this.mango,
    required this.tintInk,
    required this.softTintInk,
    required this.clasp,
    required this.envelopeShare,
    required this.error,
    required this.onError,
    required this.control,
    required this.question,
    required this.message,
    required this.onMessage,
    required this.messageAction,
  });

  final Brightness brightness;

  /// Behind every screen (`fond`).
  final Color ground;

  /// Cards, fields, bars and sheets.
  final Color surface;

  /// The front of an envelope (`surfaceEnveloppe`).
  final Color paper;

  /// Empty segments and disabled buttons (`surfaceCreuse`).
  final Color sunken;

  final Color ink;
  final Color softInk;
  final Color action;
  final Color onAction;
  final Color mint;
  final Color onMint;
  final Color lilac;
  final Color mango;

  /// Text over mint, lilac and mango (`encreTeinte`).
  final Color tintInk;
  final Color softTintInk;

  /// Where the project stands, and nothing else (`fermoir`).
  final Color clasp;

  /// The share of a price an envelope pays (`partEnveloppe`).
  final Color envelopeShare;
  final Color error;
  final Color onError;

  /// The edge of a box or a switch that is off (`controle`).
  final Color control;

  /// The "can I afford it?" button.
  final Color question;
  final Color message;
  final Color onMessage;
  final Color messageAction;

  /// The green flood is the same in both themes (`palme`).
  static const palm = Color(0xFF00573D);
  static const onPalm = Color(0xFFFFFFFF);
  static const softOnPalm = Color(0xFFC4E5D6);
  static const claspOnPalm = Color(0xFFFF7A2F);

  /// What is still to come on the stitched path.
  static const futureOnPalm = Color(0x8CFFFFFF);
  static const shade = Color(0xFF0B1F18);

  static const light = MilegoColors(
    brightness: Brightness.light,
    ground: Color(0xFFEEF2F0),
    surface: Color(0xFFFFFFFF),
    paper: Color(0xFFFFFFFF),
    sunken: Color(0xFFE3EAE6),
    ink: Color(0xFF0B1F18),
    softInk: Color(0xFF4A5D55),
    action: Color(0xFF00573D),
    onAction: Color(0xFFFFFFFF),
    mint: Color(0xFFD3EFE1),
    onMint: Color(0xFF00573D),
    lilac: Color(0xFFE4DFFB),
    mango: Color(0xFFFFE8C7),
    tintInk: Color(0xFF0B1F18),
    softTintInk: Color(0xFF4A5D55),
    clasp: Color(0xFFDE5410),
    envelopeShare: Color(0xFF5B8012),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    control: Color(0xFF7C8F87),
    question: Color(0xFF0B1F18),
    message: Color(0xFF0B1F18),
    onMessage: Color(0xFFFFFFFF),
    messageAction: Color(0xFF86DDB7),
  );

  static const dark = MilegoColors(
    brightness: Brightness.dark,
    ground: Color(0xFF0A1310),
    surface: Color(0xFF15201C),
    paper: Color(0xFF1B2823),
    sunken: Color(0xFF22302A),
    ink: Color(0xFFECF4F0),
    softInk: Color(0xFFA4B7AF),
    action: Color(0xFF86DDB7),
    onAction: Color(0xFF00301F),
    mint: Color(0xFF123F2E),
    onMint: Color(0xFFECF4F0),
    lilac: Color(0xFF302A52),
    mango: Color(0xFF4A3310),
    tintInk: Color(0xFFECF4F0),
    softTintInk: Color(0xFFC9D6D0),
    clasp: Color(0xFFFF9F66),
    envelopeShare: Color(0xFFA9D56A),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF601410),
    control: Color(0xFF7F938A),
    question: Color(0xFF2B3C35),
    message: Color(0xFFECF4F0),
    onMessage: Color(0xFF0B1F18),
    messageAction: Color(0xFF00573D),
  );

  static MilegoColors of(BuildContext context) =>
      Theme.of(context).extension<MilegoColors>() ?? light;

  bool get isDark => brightness == Brightness.dark;

  @override
  MilegoColors copyWith() => this;

  /// The theme changes at once: nothing in between has a checked contrast.
  @override
  MilegoColors lerp(MilegoColors? other, double t) =>
      other == null || t < .5 ? this : other;
}

/// Colours by their role, for widgets.
extension MilegoColorsOf on BuildContext {
  MilegoColors get colors => MilegoColors.of(this);
}
