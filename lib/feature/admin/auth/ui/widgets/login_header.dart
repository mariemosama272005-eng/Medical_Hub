import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:medical_hub/feature/admin/auth/ui/widgets/login_palette.dart';
import 'package:medical_hub/feature/admin/auth/ui/widgets/medical_heart_logo.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const MedicalHeartLogo(size: 76),
        const SizedBox(height: 16),
        Text(
          'MediCare',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            height: 1.15,
            color: LoginPalette.darkNavy,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Admin Panel',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            color: LoginPalette.textMuted,
          ),
        ),
      ],
    );
  }
}
