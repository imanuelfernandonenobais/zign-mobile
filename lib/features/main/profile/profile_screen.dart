import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:zign/common/dashed_painter.dart';
import 'package:zign/common/utils/font.dart';
import 'package:zign/common/widgets/network_image_with_skeleton.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/core/model/profile/profile_user_response.dart';
import 'package:zign/features/main/profile/bloc/profile_bloc.dart';
import 'package:zign/features/main/profile/bloc/profile_event.dart';
import 'package:zign/features/main/profile/bloc/profile_state.dart';
import 'package:zign/injection.dart';

import 'components/skeleton.dart';

class ProfileScreen extends StatefulWidget {
  @override
  State<ProfileScreen> createState(){
    return _ProfileScreenState();
  }
}

class _ProfileScreenState extends State<ProfileScreen> {
  Widget _buildShimmerListTile() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          // Icon square placeholder
          const Skeleton.rect(width: 48, height: 48, borderRadius: 12),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Label (e.g., "Nomor KTP")
                const Skeleton.rect(width: 80, height: 14),
                const SizedBox(height: 8),
                // Value (e.g., "3310...") - width infinity agar memenuhi ruang
                const Skeleton.rect(width: double.infinity, height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildShimmerProfile(){
    return SingleChildScrollView(
        child : Padding(
            padding : const EdgeInsets.symmetric(horizontal: 20),
            child : Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // --- 1. Header Section Shimmer ---
                // Avatar Circle
                const SizedBox(height: 24),
                const Skeleton.circle(size: 110),
                const SizedBox(height: 24),
                // Name Text placeholder
                const Skeleton.rect(width: 220, height: 30),
                const SizedBox(height: 12),
                // Verification Badge placeholder (capsule shape)
                const Skeleton.rect(width: 140, height: 28, borderRadius: 20),

                const SizedBox(height: 30),

                // --- 2. Action Banner Shimmer (Conditional area) ---
                // Meniru bentuk banner gradient pink
                const Skeleton.rect(height: 80, width: double.infinity, borderRadius: 16),

                const SizedBox(height: 24),

                // --- 3. Information Group Shimmer (Card Style) ---
                // Kita buat Container putih dulu sebagai 'wadah' kartu
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      // Item 1 (KTP mimic)
                      _buildShimmerListTile(),
                      // Divider mimic
                      Padding(
                        padding: const EdgeInsets.only(left: 76, right: 20),
                        child: Container(height: 1, color: Colors.grey.shade200),
                      ),
                      // Item 2 (Email mimic)
                      _buildShimmerListTile(),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // --- 4. Signature Section Shimmer ---
                // Label "E-Signature"
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: 8.0, bottom: 12),
                    child: Skeleton.rect(width: 100, height: 20),
                  ),
                ),
                // Signature Card area
                const Skeleton.rect(height: 120, width: double.infinity, borderRadius: 16),

                const SizedBox(height: 40),
              ],
            )
        )
    );
  }
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create : (context) => getIt<ProfileBloc>()..add(FetchProfileEvent()),
      child : BlocListener<ProfileBloc , ProfileState>(
        listener : ( context , state ){
        },
        child : BlocBuilder<ProfileBloc , ProfileState>(
          builder : (context , state){
            final user = state.profileUserResponse;
            if(state.loading.status == ProcessingStatus.success){
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    // 1. Header Section (Avatar + Name)
                    _ProfileHeader(user: user),

                    const SizedBox(height: 24),

                    // 2. Action Banner (UX Improvement: Call to Action yang jelas)
                    if (user?.is_verified == false)
                      _VerificationBanner(onTap: () {}),

                    const SizedBox(height: 24),

                    // 3. Information Group (Card Style)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _InfoTile(
                            icon: Icons.badge_outlined,
                            label: "Nomor KTP",
                            value: '-',
                            isVerified: user?.is_verified ?? false,
                            showCopy: true,
                          ),
                          const Divider(height: 1, indent: 60, endIndent: 20),
                          _InfoTile(
                            icon: Icons.email_outlined,
                            label: "Email Address",
                            value: user?.email ?? "",
                            isVerified: user?.is_email_verified ?? false,
                            verificationColor: Colors.green,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // 4. Signature Section (Improved Visual)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8.0, bottom: 12),
                        child: Text(
                          "E-Signature",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                          ),
                        ),
                      ),
                    ),
                    SignatureCard(isVerified: user?.is_verified ?? false),

                    const SizedBox(height: 40),
                  ],
                ),
              );
            }
            return _buildShimmerProfile();
          }
        )
      )
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final ProfileUserResponse? user;

  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
            // Avatar Container
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipOval(
                // Menggunakan Komponen Custom Anda
                child: user?.profile_picture != null
                    ? NetworkImageWithSkeleton(
                  imageUrl: user?.profile_picture ?? "",
                  width: 110,
                  height: 110,
                )
                    : Container(
                  width: 110,
                  height: 110,
                  color: Colors.grey.shade200,
                  child: Icon(Icons.person, size: 50, color: Colors.grey.shade400),
                ),
              ),
            ),
            // Edit Badge (UX Improvement)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Color(0xFFE91E63), // Primary Pink
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          user?.name ?? "",
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        // Status Badge (Visual Cue)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: user?.is_verified ?? false
                ? Colors.green.withOpacity(0.1)
                : Colors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            user?.is_verified == true ? "Verified User" : "Unverified Account",
            style: TextStyle(
              color: user?.is_verified == true ? Colors.green.shade700 : Colors.orange.shade800,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _VerificationBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _VerificationBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFE91E63), Color(0xFFFF6090)], // Gradient Pink
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE91E63).withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.shield_outlined, color: Colors.white),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Verifikasi Akun Anda",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    "Aktifkan fitur lengkap sekarang.",
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isVerified;
  final bool showCopy;
  final Color verificationColor;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.isVerified = false,
    this.showCopy = false,
    this.verificationColor = const Color(0xFFE91E63),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F7FA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.grey.shade600, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        value,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isVerified)
                      Padding(
                        padding: const EdgeInsets.only(left: 4.0),
                        child: Icon(Icons.check_circle, color: verificationColor, size: 14),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (showCopy)
            IconButton(
              icon: Icon(Icons.copy_rounded, size: 18, color: Colors.grey.shade400),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied to clipboard!')),
                );
              },
            ),
        ],
      ),
    );
  }
}

class SignatureCard extends StatelessWidget {
  final bool? isVerified;

  const SignatureCard({super.key, required this.isVerified});

  @override
  Widget build(BuildContext context) {
    const double borderRadiusValue = 16.0;

    return Container(
      height: 120,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadiusValue),
        border: isVerified == true
            ? Border.all(color: Colors.grey.shade300)
            : null,
      ),
      child: isVerified == true
          ? Center(
        child: Text(
          "Rifki",
          style: TextStyle(
            fontFamily: 'Cursive',
            fontSize: 40,
            color: Colors.black87,
          ),
        ),
      )
          : Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            await context.pushNamed("uploadSignature");
          },
          borderRadius: BorderRadius.circular(borderRadiusValue),
          splashColor: const Color(0xFFE91E63).withOpacity(0.1),
          highlightColor: const Color(0xFFE91E63).withOpacity(0.05),
          child: CustomPaint(
            painter: DashedPainter(
              color: const Color(0xFFE91E63),
              strokeWidth: 1.5,
              radius: borderRadiusValue,
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                      Icons.edit_note_rounded,
                      color: const Color(0xFFE91E63).withOpacity(0.8),
                      size: 32
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Tap to Sign",
                    style: TextStyle(
                      color: const Color(0xFFE91E63).withOpacity(0.8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}