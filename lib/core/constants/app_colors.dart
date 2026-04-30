import 'package:flutter/material.dart';

class AppColors {
  // Private constructor - no one can create an instance of this class
  AppColors._();

  // ── Brand Colors ──────────────────────────────────────────────
  static const Color primary = Color(0xFF1E3A5F);      // Deep navy blue
  static const Color primaryLight = Color(0xFF2E6DA4); // Lighter blue
  static const Color accent = Color(0xFF00BCD4);       // Cyan accent

  // ── Status Colors ─────────────────────────────────────────────
  static const Color success = Colors.green;
  static const Color warning = Colors.amber;
  static const Color error = Colors.red;
  static const Color info = Colors.blue;

  // ── Priority Colors ───────────────────────────────────────────
  static const Color priorityLow = Colors.green;
  static const Color priorityMedium = Colors.amber;
  static const Color priorityHigh = Colors.orange;
  static const Color priorityCritical = Colors.red;

  // ── Complaint Status Colors ───────────────────────────────────
  static const Color statusOpen = Colors.blue;
  static const Color statusInProgress = Colors.orange;
  static const Color statusPending = Colors.amber;
  static const Color statusResolved = Colors.green;
  static const Color statusClosed = Colors.grey;
  static const Color statusEscalated = Colors.red;

  // ── Neutral Colors ────────────────────────────────────────────
  static const Color background = Color(0xFFF5F7FA);  // Light grey background
  static const Color surface = Colors.white;
  static const Color cardBackground = Colors.white;
  static const Color divider = Color(0xFFE0E0E0);     // Light grey divider

  // ── Text Colors ───────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1A1A2E);  // Very dark navy
  static const Color textSecondary = Color(0xFF6B7280); // Medium grey
  static const Color textHint = Color(0xFF9CA3AF);      // Light grey
  static const Color textOnPrimary = Colors.white;

  // ── Dark Mode Colors ──────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0F172A); // Very dark navy
  static const Color darkSurface = Color(0xFF1E293B);    // Dark navy
  static const Color darkCard = Color(0xFF334155);       // Medium dark navy
}