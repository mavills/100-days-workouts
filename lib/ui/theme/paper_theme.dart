import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PaperColors {
  final Color paper;
  final Color paperDeep;
  final Color paperEdge;
  final Color ruleLine;
  final Color ink;
  final Color inkSoft;
  final Color inkFaint;
  final Color tea;
  final Color teaSoft;
  final Color moss;
  final Color rose;
  final Color stamp;

  const PaperColors({
    required this.paper,
    required this.paperDeep,
    required this.paperEdge,
    required this.ruleLine,
    required this.ink,
    required this.inkSoft,
    required this.inkFaint,
    required this.tea,
    required this.teaSoft,
    required this.moss,
    required this.rose,
    required this.stamp,
  });

  static const light = PaperColors(
    paper: Color(0xFFF4ECDC),
    paperDeep: Color(0xFFEBE1CD),
    paperEdge: Color(0xFFDDCFB4),
    ruleLine: Color(0x175A4128),
    ink: Color(0xFF3B2A1C),
    inkSoft: Color(0xFF6B5642),
    inkFaint: Color(0xFFA08867),
    tea: Color(0xFFA4643B),
    teaSoft: Color(0xFFC9935F),
    moss: Color(0xFF6B7A4A),
    rose: Color(0xFFB36A5E),
    stamp: Color(0xFF9A3F2E),
  );

  static const dark = PaperColors(
    paper: Color(0xFF20180F),
    paperDeep: Color(0xFF2A2015),
    paperEdge: Color(0xFF3B2E1F),
    ruleLine: Color(0x12E6D2AF),
    ink: Color(0xFFEAD9BF),
    inkSoft: Color(0xFFB5A286),
    inkFaint: Color(0xFF7A6A52),
    tea: Color(0xFFD89A6A),
    teaSoft: Color(0xFFB07A4E),
    moss: Color(0xFFA8B57A),
    rose: Color(0xFFD48B80),
    stamp: Color(0xFFD9704F),
  );
}

class PaperTheme extends InheritedWidget {
  final PaperColors colors;

  const PaperTheme({
    super.key,
    required this.colors,
    required super.child,
  });

  static PaperColors of(BuildContext context) {
    final inherited = context.dependOnInheritedWidgetOfExactType<PaperTheme>();
    assert(inherited != null, 'PaperTheme missing from widget tree');
    return inherited!.colors;
  }

  @override
  bool updateShouldNotify(PaperTheme oldWidget) => oldWidget.colors != colors;
}

TextStyle mono(
  BuildContext context, {
  double? size,
  double? letterSpacing,
  Color? color,
  FontWeight? weight,
}) =>
    GoogleFonts.jetBrainsMono(
      fontSize: size ?? 11,
      letterSpacing: letterSpacing ?? 2.2,
      color: color,
      fontWeight: weight ?? FontWeight.w400,
      height: 1.1,
    );

TextStyle body(
  BuildContext context, {
  double? size,
  FontWeight? weight,
  Color? color,
  FontStyle? style,
  double? height,
  double? letterSpacing,
}) =>
    GoogleFonts.interTight(
      fontSize: size ?? 16,
      fontWeight: weight ?? FontWeight.w400,
      color: color,
      fontStyle: style,
      height: height,
      letterSpacing: letterSpacing,
    );
