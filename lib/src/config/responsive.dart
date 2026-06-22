import 'package:flutter/material.dart';

class ResponsiveBreakpoints {
  static const double phone = 600;
  static const double tablet = 1200;

  static bool isPhone(BuildContext context) =>
      MediaQuery.of(context).size.width < phone;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= phone &&
      MediaQuery.of(context).size.width < tablet;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= tablet;

  static double padding(BuildContext context) =>
      isPhone(context) ? 8 : (isTablet(context) ? 16 : 24);

  static double cardPadding(BuildContext context) =>
      isPhone(context) ? 12 : 16;

  static double screenMaxWidth(BuildContext context) =>
      isDesktop(context) ? 1200 : double.infinity;

  static int gridColumns(BuildContext context) =>
      isPhone(context) ? 1 : (isTablet(context) ? 2 : 3);
}

class DirectionalText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  const DirectionalText(this.text, {super.key, this.style, this.textAlign});

  @override
  Widget build(BuildContext context) {
    final hasArabic = _containsArabic(text);
    final hasLatin = _containsLatin(text);

    if (!hasArabic || !hasLatin) {
      return Text(
        text,
        style: style,
        textAlign: textAlign ?? (hasArabic ? TextAlign.right : TextAlign.left),
        textDirection: hasArabic ? TextDirection.rtl : TextDirection.ltr,
      );
    }

    final arabicBlock = RegExp(r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\u00C0-\u024F\w\s\d\+{}();#=\.\/<>_-]+');
    final matches = arabicBlock.allMatches(text);
    final spans = <InlineSpan>[];
    int lastEnd = 0;

    for (final match in matches) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, match.start), style: style));
      }
      spans.add(TextSpan(text: match.group(0), style: style));
      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd), style: style));
    }

    return RichText(
      text: TextSpan(children: spans),
      textDirection: TextDirection.rtl,
      textAlign: textAlign ?? TextAlign.right,
    );
  }

  bool _containsArabic(String s) =>
      s.contains(RegExp(r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]'));

  bool _containsLatin(String s) {
    for (int i = 0; i < s.length; i++) {
      final c = s.codeUnitAt(i);
      if ((c >= 0x41 && c <= 0x5A) || (c >= 0x61 && c <= 0x7A) || (c >= 0x30 && c <= 0x39)) return true;
    }
    return false;
  }
}
