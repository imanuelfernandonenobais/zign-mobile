import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:zign/common/utils/font.dart';
import 'package:zign/core/constants/app_colors.dart';

class LinkableText extends StatelessWidget {
  /// The full text to be displayed.
  final String text;

  /// A list of substrings within [text] that should be treated as clickable links.
  final List<String> linkTexts;

  /// A callback function that is triggered when a link is tapped.
  /// It returns the index of the tapped link from the [linkTexts] list and the link text itself.
  final void Function(int index, String text)? onLinkTap;

  final AppFontTypeScale fontTypeScale;
  final TextAlign textAlign;

  const LinkableText({
    super.key,
    required this.text,
    required this.linkTexts,
    this.onLinkTap,
    this.fontTypeScale = AppFontTypeScale.caption,
    this.textAlign = TextAlign.left,
  });

  @override
  Widget build(BuildContext context) {
    final List<TextSpan> textSpans = _buildTextSpans();

    return RichText(
      textAlign: textAlign,
      text: TextSpan(
        // Default style for all text spans
        style: AppFont.getFont(scale: fontTypeScale, color: AppColors.black1),
        children: textSpans,
      ),
    );
  }

  /// Parses the main text and builds a list of [TextSpan]s,
  /// separating regular text from link text.
  List<TextSpan> _buildTextSpans() {
    final List<TextSpan> spans = [];
    if (linkTexts.isEmpty) {
      spans.add(TextSpan(
          style: AppFont.getFont(scale: fontTypeScale , color : AppColors.black1),
          text: text
      ));
      return spans;
    }

    // Create a RegExp pattern that finds any of the linkTexts.
    // RegExp.escape is used to safely handle special characters in link texts.
    final String pattern = linkTexts.map((link) => RegExp.escape(link)).join('|');
    final RegExp regex = RegExp(pattern);

    int lastMatchEnd = 0;

    // Find all matches of the pattern in the text.
    for (final Match match in regex.allMatches(text)) {
      // Add the text segment before the current match.
      if (match.start > lastMatchEnd) {
        spans.add(TextSpan(
          style: AppFont.getFont(scale: fontTypeScale , color : AppColors.black1),
          text: text.substring(lastMatchEnd, match.start),
        ));
      }

      // Add the matched link text with its specific style and tap gesture.
      final String linkText = match.group(0)!;
      final int linkIndex = linkTexts.indexOf(linkText);

      spans.add(TextSpan(
        text: linkText,
        style: AppFont.getFont(
            scale: fontTypeScale,
            color: AppColors.blue1,
            decoration: AppFontDecoration.underline,
            decorationColor: AppColors.blue1
        ),
        recognizer: TapGestureRecognizer()
          ..onTap = () {
            // Trigger the callback with the index and text of the tapped link.
            onLinkTap?.call(linkIndex, linkText);
          },
      ));

      lastMatchEnd = match.end;
    }

    // Add any remaining text after the last match.
    if (lastMatchEnd < text.length) {
      spans.add(TextSpan(style: AppFont.getFont(scale: fontTypeScale), text: text.substring(lastMatchEnd)));
    }

    return spans;
  }
}