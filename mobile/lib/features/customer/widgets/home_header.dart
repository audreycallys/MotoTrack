import 'package:flutter/material.dart';

import '../../profile/models/profile_model.dart';

class HomeHeader extends StatelessWidget {
  final ProfileModel profile;
  final VoidCallback onProfileTap;

  const HomeHeader({
    super.key,
    required this.profile,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base background
        Positioned.fill(child: Container(color: const Color(0xFF1C2333))),

        // Automotive background
        Positioned.fill(
          child: Image.asset(
            'assets/images/automotive_header.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
            errorBuilder: (context, error, stackTrace) {
              return const SizedBox.shrink();
            },
          ),
        ),

        // Dark gradient overlay
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xF2111827),
                  Color(0xCC1C2333),
                  Color(0x701C2333),
                ],
              ),
            ),
          ),
        ),

        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 72),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Brand and profile
                Row(
                  children: [
                    Image.asset(
                      'assets/logos/logo_white.png',
                      width: 38,
                      height: 32,
                      fit: BoxFit.contain,
                    ),

                    const SizedBox(width: 10),

                    const Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Moto',
                              style: TextStyle(color: Colors.white),
                            ),
                            TextSpan(
                              text: 'Track',
                              style: TextStyle(color: Color(0xFFF56413)),
                            ),
                          ],
                        ),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    _buildProfileAvatar(),
                  ],
                ),

                const SizedBox(height: 30),

                const Text(
                  'Welcome back,',
                  style: TextStyle(fontSize: 13, color: Color(0xFFD1D5DB)),
                ),

                const SizedBox(height: 5),

                Text(
                  'Hello, ${profile.firstName}!',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),

                const SizedBox(height: 9),

                const Text(
                  'Keep your motorcycle road-ready.',
                  style: TextStyle(
                    color: Color(0xFFD1D5DB),
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileAvatar() {
    return Material(
      color: Colors.white.withValues(alpha: 0.12),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onProfileTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: profile.hasProfileImage
              ? Image.network(
                  profile.profileImageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.person_outline_rounded,
                      color: Colors.white,
                      size: 24,
                    );
                  },
                )
              : const Icon(
                  Icons.person_outline_rounded,
                  color: Colors.white,
                  size: 24,
                ),
        ),
      ),
    );
  }
}
