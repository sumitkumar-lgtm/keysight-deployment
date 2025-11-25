import 'package:flutter/services.dart';

class SearchInputFormatter extends TextInputFormatter {
  // Disallow MongoDB special symbols -> ^ $ * + ? ( ) [ ] { } | \
  final _disallowed = RegExp(r'[\$\^\*\?\(\)\[\]\{\}\|\\\x00]');

  @override
  TextEditingValue formatEditUpdate(
    final TextEditingValue oldValue,
    final TextEditingValue newValue,
  ) {
    // If the new text contains disallowed symbols, strip them out
    final filtered = newValue.text.replaceAll(_disallowed, '');

    return newValue.copyWith(
      text: filtered,
      selection: updateCursorPosition(filtered, newValue.selection),
    );
  }

  // Keep the cursor in a natural position
  TextSelection updateCursorPosition(final String text, final TextSelection selection) {
    final baseOffset = selection.baseOffset.clamp(0, text.length);
    final extentOffset = selection.extentOffset.clamp(0, text.length);
    return TextSelection(baseOffset: baseOffset, extentOffset: extentOffset);
  }
}
