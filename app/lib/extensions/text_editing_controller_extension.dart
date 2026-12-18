import 'package:flutter/widgets.dart';

/// Text synchronization for controllers shared by input widgets.
extension TextEditingControllerExtension on TextEditingController {
  /// Updates the text only when [newText] differs from the current text.
  ///
  /// Unchanged text preserves the selection and composing range. Changed text
  /// moves the caret to the end and clears the composing range.
  void setTextIfChanged(String newText) {
    if (text == newText) return;
    value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
