// lib/features/call/presentation/views/ringing_screen.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hudhud/controllers/incoming_call_controller.dart';
import 'package:hudhud/core/utils/app_colors.dart';

class RingingScreen extends StatefulWidget {
  const RingingScreen({super.key});
  static const String routeName = '/RingingScreen';

  @override
  State<RingingScreen> createState() => _RingingScreenState();
}

class _RingingScreenState extends State<RingingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<IncomingCallController>()) {
      Get.put(IncomingCallController(), permanent: true);
    }
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.88, end: 1.12).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use GetBuilder — safe with both .obs and update() calls.
    // Avoids the "improper use of Obx" error caused by reading .obs values
    // from a controller fetched outside the Obx builder scope.
    return GetBuilder<IncomingCallController>(
      builder: (ctrl) {
        final caller = ctrl.callerJid.value;
        final isVideo = ctrl.isVideoCall.value;

        return WillPopScope(
          onWillPop: () async {
            await ctrl.declineCall();
            return true;
          },
          child: Scaffold(
            body: Container(
              decoration: const BoxDecoration(
                gradient: AppColors.primaryButtonGradient,
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    const Spacer(flex: 2),

                    // ── Pulsing avatar ─────────────────────────────────────
                    AnimatedBuilder(
                      animation: _pulseAnim,
                      builder: (_, child) => Transform.scale(
                        scale: _pulseAnim.value,
                        child: child,
                      ),
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.15),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.6),
                            width: 3,
                          ),
                        ),
                        child: const Icon(
                          Icons.person,
                          size: 64,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ── Caller name ────────────────────────────────────────
                    Text(
                      caller.isNotEmpty ? caller : '...',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isVideo ? 'مكالمة فيديو واردة' : 'مكالمة صوتية واردة',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: 16,
                        fontFamily: 'Cairo',
                      ),
                    ),

                    const Spacer(flex: 3),

                    // ── Decline / Accept ───────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _RingButton(
                            icon: Icons.call_end,
                            color: Colors.red.shade600,
                            label: 'رفض',
                            onTap: () async {
                              await ctrl.declineCall();
                              Get.back();
                            },
                          ),
                          _RingButton(
                            icon: isVideo ? Icons.videocam : Icons.call,
                            color: Colors.green.shade600,
                            label: 'قبول',
                            onTap: () async {
                              await ctrl.acceptCall();
                              if (Get.currentRoute == RingingScreen.routeName) {
                                Get.back();
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RingButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _RingButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.45),
                  blurRadius: 18,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 34),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'Cairo',
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}