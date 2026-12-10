import 'package:flutter/material.dart';

/// Shows a short text message at the bottom of the screen, replacing
/// any message that is still showing.
/// For a message with a button (like Undo), build the SnackBar yourself.
void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
