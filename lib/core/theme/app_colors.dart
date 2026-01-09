import 'package:flutter/material.dart';

class AppColors {
  // Primary colors
  static const Color primary = Color(0xFF2F4156); 
  static const Color secondary = Color(0xFF567C8D); 
  static const Color background = Color(0xFFEFF3FA); //  Blue

  // Status colors
  static const Color statusApplied = Color(0xFF3B82F6); // Blue
  static const Color statusInterviewing = Color(0xFFF59E0B); // orange
  static const Color statusOffer = Color(0xFF8B5CF6); // Purple
  static const Color statusAccepted = Color(0xFF10B981); // Green
  static const Color statusRejected = Color(0xFFEF4444); // Red

  // Action colors
  static const Color edit = Color(0xFF10B981);
  static const Color delete = Color(0xFFEF4444);

  // Neutral colors
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color darkBg = Color(0xFF0B1320);
  static const Color darkSurface = Color(0xFF162234);

  // Utility colors
  static const Color notification = Color(0xFFEF4444);
  static const Color selectedDay = Color(0xFF38BDF8);
  static const Color weekend = Color(0xFF64748B);

  // Dark mode colors
  static const Color darkPrimary = Color(0xFF2F4156);
  static const Color darkSecondary = Color(0xFF567C8D);

  // Helper methods
  static Color getStatusColor(String status) {
    switch (status) {
      case 'applied':
        return statusApplied;
      case 'interviewing':
        return statusInterviewing;
      case 'offer':
        return statusOffer;
      case 'accepted':
        return statusAccepted;
      case 'rejected':
        return statusRejected;
      default:
        return statusApplied;
    }
  }

  static Color colorFromString(String text) {
    final colors = [
      const Color(0xFF2563EB),
      const Color(0xFF38BDF8),
      const Color(0xFFF59E0B),
      const Color(0xFF22C55E),
      const Color(0xFFEF4444),
    ];
    final hash = text.codeUnits.fold(0, (prev, u) => prev + u);
    return colors[hash % colors.length];
  }
}
