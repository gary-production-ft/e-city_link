import 'package:flutter/widgets.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Placeholder registry for custom Nashik Transit transport pictograms.
///
/// Currently backed by [LucideIcons] and designed to be swapped to custom
/// vector/icon-font assets without touching feature widgets.
abstract final class TransitPictograms {
  static const IconData bus = LucideIcons.bus;
  static const IconData electricBus = LucideIcons.zap;
  static const IconData busStop = LucideIcons.mapPin;
  static const IconData interchange = LucideIcons.gitBranch;
  static const IconData liveSignal = LucideIcons.radio;
  static const IconData route = LucideIcons.navigation;
  static const IconData ticket = LucideIcons.ticket;
  static const IconData alert = LucideIcons.alertTriangle;
  static const IconData clock = LucideIcons.clock;
}
