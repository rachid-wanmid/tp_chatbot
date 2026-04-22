import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class InteractiveMascot extends StatefulWidget {
  final double size;
  const InteractiveMascot({super.key, this.size = 150});

  @override
  State<InteractiveMascot> createState() => _InteractiveMascotState();
}

class _InteractiveMascotState extends State<InteractiveMascot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _floatingAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _floatingAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _floatingAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, -_floatingAnimation.value),
          child: Lottie.asset(
            'assets/mascot.json',
            height: widget.size,
            width: widget.size,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              print('Lottie Error: $error');
              return Image.asset('assets/mascot.png', height: widget.size);
            },
          ),
        );
      },
    );
  }
}
