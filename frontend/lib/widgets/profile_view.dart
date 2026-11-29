import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_button.dart';

/// Halaman profil sederhana: ikon avatar, nama pengguna, role, dan tombol keluar.
/// Dipakai oleh tab Profil pembeli maupun penjual.
class ProfileView extends StatelessWidget {
  const ProfileView({
    super.key,
    required this.name,
    required this.role,
    required this.onLogout,
  });

  final String name;
  final String role;
  final VoidCallback onLogout;

  String get _roleLabel => role == 'penjual' ? 'Penjual' : 'Pembeli';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF5EFE6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      size: 44,
                      color: Color(0xFF8C4A27),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Halo, $name',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    height: 30 / 22,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF2B2118),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Masuk sebagai $_roleLabel.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    height: 22 / 14,
                    color: const Color(0xFF6E5D4F),
                  ),
                ),
                const SizedBox(height: 28),
                AppButton(
                  label: 'Keluar',
                  outlined: true,
                  onPressed: onLogout,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
