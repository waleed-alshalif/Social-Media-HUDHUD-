import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';

class AudioWaveformWidget extends StatefulWidget {
  final bool isAnimating;
  final Color? color;
  final double height;
  final int barCount;

  const AudioWaveformWidget({
    super.key,
    this.isAnimating = false,
    this.color,
    this.height = 30,
    this.barCount = 20,
    // تم إزالة width لأنه سيتم حسابه تلقائياً
  });

  @override
  State<AudioWaveformWidget> createState() => _AudioWaveformWidgetState();
}

class _AudioWaveformWidgetState extends State<AudioWaveformWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<double> _barHeights = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < widget.barCount; i++) {
      _barHeights.add(_random.nextDouble());
    }

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    )..addListener(_updateHeights);

    if (widget.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AudioWaveformWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAnimating != oldWidget.isAnimating) {
      if (widget.isAnimating) {
        _controller.repeat();
      } else {
        _controller.stop();
        _resetToStaticWave();
      }
    }
  }

  void _updateHeights() {
    if (mounted) {
      setState(() {
        for (int i = 0; i < widget.barCount; i++) {
          double target = _random.nextDouble();
          _barHeights[i] = Color.lerp(
                  Color.fromARGB(255, (_barHeights[i] * 255).toInt(), 0, 0),
                  Color.fromARGB(255, (target * 255).toInt(), 0, 0),
                  0.2)!
              .red /
              255.0;
        }
      });
    }
  }

  void _resetToStaticWave() {
    setState(() {
      for (int i = 0; i < widget.barCount; i++) {
        double x = i / widget.barCount * 2 * pi;
        _barHeights[i] = (sin(x) + 1) / 2 * 0.6 + 0.2;
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final barColor = widget.color ?? AppColors.primaryButton;
    
    return SizedBox(
      height: widget.height,
      // ✅ استخدام LayoutBuilder لحساب العرض المتاح بدقة ومنع الانهيار
      child: LayoutBuilder(
        builder: (context, constraints) {
          // نأخذ العرض المتاح، أو قيمة افتراضية إذا كان غير محدود
          final availableWidth = constraints.maxWidth.isFinite ? constraints.maxWidth : 200.0;
          final barWidth = (availableWidth / widget.barCount) * 0.6;

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(widget.barCount, (index) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                width: barWidth, // استخدام العرض المحسوب
                height: widget.height * (_barHeights[index].clamp(0.1, 1.0)),
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}