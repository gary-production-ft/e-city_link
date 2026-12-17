import 'package:flutter/material.dart';

/// Corner radius tokens for Nashik Transit.
abstract final class AppRadius {
  static const double sm = 8;
  static const double button = 12;
  static const double buttonLg = 14;
  static const double card = 16;
  static const double cardLg = 20;
  static const double chip = 20;
  static const double pill = 999;

  static const BorderRadius buttonBorder = BorderRadius.all(
    Radius.circular(button),
  );
  static const BorderRadius cardBorder = BorderRadius.all(
    Radius.circular(card),
  );
  static const BorderRadius cardLgBorder = BorderRadius.all(
    Radius.circular(cardLg),
  );
  static const BorderRadius chipBorder = BorderRadius.all(
    Radius.circular(chip),
  );
}
