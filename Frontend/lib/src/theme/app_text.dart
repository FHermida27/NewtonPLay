import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppText {
  static final heading = GoogleFonts.lora(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
  );

  static final subtitle = GoogleFonts.poppins(
    fontSize: 18,
    color: AppColors.textDark,
    fontWeight: FontWeight.w600,
  );

  static final body = GoogleFonts.poppins(
    fontSize: 16,
    color: AppColors.textLight,
  );
}
