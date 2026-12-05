import 'package:flutter/widgets.dart';

import 'common_ar.dart';
import 'workflow_ar.dart';

extension AppStrings on BuildContext {
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';

  /// Messages use their English copy as a stable, readable key.
  String tr(String english, {Map<String, String> values = const {}}) {
    var message = isArabic
        ? commonArabic[english] ?? workflowArabic[english] ?? english
        : english;
    for (final entry in values.entries) {
      message = message.replaceAll('{${entry.key}}', entry.value);
    }
    return message;
  }
}

/// A const-friendly Text wrapper for stable UI messages.
class LText extends StatelessWidget {
  const LText(
    this.message, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  });

  final String message;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;

  @override
  Widget build(BuildContext context) {
    return Text(
      context.tr(message),
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
    );
  }
}
