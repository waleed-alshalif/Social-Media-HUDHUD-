// import 'package:flutter/material.dart';
// import 'package:hudhud/core/utils/app_colors.dart';
// import 'package:hudhud/features/chat/presentation/view/widgets/input_message_chat_view.dart'; // لاستيراد RecordingState

// class ChatSendButton extends StatefulWidget {
//   final bool hasText;
//   final RecordingState recordingState;
//   final VoidCallback onSendTap;
//   final VoidCallback onRecordStart;
//   final VoidCallback onRecordEnd;
//   final VoidCallback onRecordCancel;
//   final VoidCallback onRecordLock;

//   final Function(Offset offset)? onDragUpdate;

//   const ChatSendButton({
//     super.key,
//     required this.hasText,
//     required this.recordingState,
//     required this.onSendTap,
//     required this.onRecordStart,
//     required this.onRecordEnd,
//     required this.onRecordCancel,
//     required this.onRecordLock,
//     this.onDragUpdate,
//   });

//   @override
//   State<ChatSendButton> createState() => _ChatSendButtonState();
// }

// class _ChatSendButtonState extends State<ChatSendButton>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   late Animation<double> _scaleAnimation;

//   // لتتبع حركة الزر مع الإصبع
//   Offset _dragPosition = Offset.zero;

//   static const double _lockThreshold = -60.0;
//   static const double _cancelThreshold = -100.0;

//   bool _isLocked = false;
//   bool _isCancelled = false;

//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 150),
//     );
//     _scaleAnimation = Tween<double>(
//       begin: 1.0,
//       end: 1.8,
//     ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
//   }

//   @override
//   void didUpdateWidget(covariant ChatSendButton oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     // إعادة تعيين الحالة إذا تغير الوضع (نص أو توقف تسجيل)
//     if (widget.hasText || widget.recordingState == RecordingState.Unset) {
//       _controller.reverse();
//       _dragPosition = Offset.zero;
//       _isLocked = false;
//       _isCancelled = false;
//     }
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     // تحديد الحالة الحالية
//     final bool isSendingText = widget.hasText;
//     final bool isRecordingActive =
//         widget.recordingState == RecordingState.Recording;
//     final bool isLockedOrStopped =
//         widget.recordingState == RecordingState.Stopped ||
//         widget.recordingState == RecordingState.Locked;

//     // هل الزر في وضع الميكروفون القابل للتفاعل (ليس نصاً وليس مقفلاً)
//     final bool isMicInteractive = !isSendingText && !isLockedOrStopped;

//     // تحديد الألوان والأيقونات بناءً على الحالة
//     final Color buttonColor = isRecordingActive
//         ? Colors.red
//         : AppColors.primaryButton;

//     final Widget iconWidget = (isSendingText || isLockedOrStopped)
//         ? Transform(
//             key: const ValueKey('send'), // مفتاح لتمييز الأيقونة للانيميشن
//             alignment: Alignment.center,
//             transform: Matrix4.rotationZ(
//               3.14159,
//             ), // تدوير أيقونة الإرسال لليسار
//             child: const Icon(
//               Icons.send_rounded,
//               color: Colors.white,
//               size: 22,
//             ),
//           )
//         : const Icon(
//             Icons.mic_rounded,
//             key: ValueKey('mic'), // مفتاح لتمييز الأيقونة للانيميشن
//             color: Colors.white,
//             size: 24,
//           );

//     // تحديد وظائف الضغط
//     final VoidCallback? onTap = isMicInteractive
//         ? () {
//             ScaffoldMessenger.of(context).hideCurrentSnackBar();
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(
//                 content: Text('اضغط مطولاً للتسجيل'),
//                 duration: Duration(seconds: 1),
//               ),
//             );
//           }
//         : (isSendingText ? widget.onSendTap : widget.onRecordEnd);

//     // ✅ هيكل موحد لضمان انسيابية الأنيميشن عند تغيير الحالة
//     return GestureDetector(
//       onTap: onTap,

//       // إيماءات الضغط المطول (فقط في وضع الميكروفون التفاعلي)
//       onLongPressStart: isMicInteractive
//           ? (_) {
//               _isLocked = false;
//               _isCancelled = false;
//               _dragPosition = Offset.zero;
//               _controller.forward();
//               widget.onRecordStart();
//             }
//           : null,

//       onLongPressMoveUpdate: isMicInteractive
//           ? (details) {
//               if (_isLocked || _isCancelled) return;

//               final offset = details.offsetFromOrigin;

//               setState(() {
//                 double dy = offset.dy.clamp(_lockThreshold * 1.5, 0.0);
//                 double dx = offset.dx.clamp(_cancelThreshold * 1.2, 0.0);
//                 _dragPosition = Offset(dx, dy);
//               });

//               if (widget.onDragUpdate != null) {
//                 widget.onDragUpdate!(offset);
//               }

//               if (offset.dy < _lockThreshold) {
//                 _isLocked = true;
//                 _controller.reverse();
//                 _dragPosition = Offset.zero;
//                 widget.onRecordLock();
//               } else if (offset.dx < _cancelThreshold) {
//                 _isCancelled = true;
//                 _controller.reverse();
//                 _dragPosition = Offset.zero;
//                 widget.onRecordCancel();
//               }
//             }
//           : null,

//       onLongPressEnd: isMicInteractive
//           ? (_) {
//               _controller.reverse();
//               setState(() => _dragPosition = Offset.zero);
//               if (!_isLocked && !_isCancelled) {
//                 widget.onRecordEnd();
//               }
//             }
//           : null,

//       onLongPressCancel: isMicInteractive
//           ? () {
//               _controller.reverse();
//               setState(() => _dragPosition = Offset.zero);
//               if (!_isLocked && !_isCancelled) {
//                 widget.onRecordCancel();
//               }
//             }
//           : null,

//       child: Transform.translate(
//         offset: _dragPosition,
//         child: ScaleTransition(
//           scale: _scaleAnimation,
//           child: _buildButtonContainer(
//             iconWidget: iconWidget,
//             color: buttonColor,
//             isRecording: isRecordingActive,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildButtonContainer({
//     required Widget iconWidget,
//     required Color color,
//     bool isRecording = false,
//   }) {
//     return AnimatedContainer(
//       duration: const Duration(
//         milliseconds: 200,
//       ), // انيميشن لتغيير اللون والحجم
//       width: 48,
//       height: 48,
//       decoration: BoxDecoration(
//         color: color,
//         shape: BoxShape.circle,
//         boxShadow: [
//           BoxShadow(
//             color: color.withOpacity(0.3),
//             blurRadius: isRecording ? 12 : 6,
//             offset: const Offset(0, 3),
//             spreadRadius: isRecording ? 2 : 0,
//           ),
//         ],
//       ),
//       // ✅ إضافة AnimatedSwitcher لعمل انيميشن سلس عند تبديل الأيقونات
//       child: Center(
//         child: AnimatedSwitcher(
//           duration: const Duration(milliseconds: 200),
//           transitionBuilder: (child, animation) {
//             // تأثير التكبير والتصغير عند التبديل
//             return ScaleTransition(scale: animation, child: child);
//           },
//           child: iconWidget,
//         ),
//       ),
//     );
//   }
// }




import 'package:flutter/material.dart';
// import 'package:hudhud/core/utils/app_colors.dart';

class ChatSendButton extends StatelessWidget {
  final IconData icon;
  final Color backgroundColor;
  final VoidCallback onTap;
  final bool isRecording;

  const ChatSendButton({
    super.key,
    required this.icon,
    required this.backgroundColor,
    required this.onTap,
    this.isRecording = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        // تكبير الزر قليلاً إذا كان في وضع التسجيل (الإرسال النهائي)
        width: isRecording ? 55 : 48,
        height: isRecording ? 55 : 48,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: backgroundColor.withOpacity(0.3),
              blurRadius: isRecording ? 10 : 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        // تأثير ناعم عند تغير الأيقونة (مثلاً من مايكروفون إلى إرسال)
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) {
            return ScaleTransition(scale: animation, child: child);
          },
          child: Icon(
            icon,
            key: ValueKey<IconData>(icon),
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    );
  }
}