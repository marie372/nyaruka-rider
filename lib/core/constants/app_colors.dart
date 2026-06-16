import 'package:flutter/material.dart';

/// Nyaruka Transport — Design Tokens: Colors
/// Primary background: #0f172a (dark navy)
/// Accent: #f5a623 (Nyaruka gold/amber)
abstract class AppColors {
  // ── Brand ──────────────────────────────────────────────
  static const Color primary = Color(0xFFF5A623);       // Nyaruka gold
  static const Color primaryDark = Color(0xFFD4891A);   // pressed/hover gold
  static const Color primaryLight = Color(0xFFFFC84A);  // light gold tint

  // ── Backgrounds ────────────────────────────────────────
  static const Color bgDark = Color(0xFF0F172A);        // main dark bg
  static const Color bgCard = Color(0xFF1E293B);        // card / surface
  static const Color bgCardLight = Color(0xFF334155);   // elevated card
  static const Color bgWhite = Color(0xFFFFFFFF);       // light screens
  static const Color bgLightSurface = Color(0xFFF8FAFC); // light card bg

  // ── Text ───────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFFFFFFF);      // on dark
  static const Color textSecondary = Color(0xFF94A3B8);    // muted on dark
  static const Color textDark = Color(0xFF0F172A);         // on light bg
  static const Color textMuted = Color(0xFF64748B);        // subtle label

  // ── Semantic ───────────────────────────────────────────
  static const Color success = Color(0xFF22C55E);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // ── Borders / Dividers ─────────────────────────────────
  static const Color border = Color(0xFF334155);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFF1E293B);

  // ── Misc ───────────────────────────────────────────────
  static const Color overlay = Color(0x80000000);
  static const Color shimmer = Color(0xFF2D3748);
}