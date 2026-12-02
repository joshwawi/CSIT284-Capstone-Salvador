import 'package:flutter/material.dart';

class SchoolDoodleBackground extends StatefulWidget {
  const SchoolDoodleBackground({super.key});

  @override
  State<SchoolDoodleBackground> createState() => _SchoolDoodleBackgroundState();
}

class _SchoolDoodleBackgroundState extends State<SchoolDoodleBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;

            return Stack(
              key: const Key('school-doodle-background'),
              children: [
                Positioned(
                  left: width * 0.06,
                  top: height * 0.08,
                  child: Transform.rotate(
                    angle: -0.15,
                    child: const _Doodle(
                      icon: Icons.menu_book_rounded,
                      size: 62,
                      color: Color(0x5528688F),
                    ),
                  ),
                ),
                Positioned(
                  right: width * 0.08,
                  top: height * 0.07,
                  child: Transform.rotate(
                    angle: 0.12,
                    child: const _Doodle(
                      icon: Icons.school_outlined,
                      size: 66,
                      color: Color(0x55D68162),
                    ),
                  ),
                ),
                Positioned(
                  left: width * 0.025,
                  top: height * 0.45,
                  child: Transform.rotate(
                    angle: -0.4,
                    child: const _Doodle(
                      icon: Icons.edit_outlined,
                      size: 54,
                      color: Color(0x55D39A38),
                    ),
                  ),
                ),
                Positioned(
                  right: width * 0.035,
                  top: height * 0.43,
                  child: Transform.rotate(
                    angle: 0.1,
                    child: const _Doodle(
                      icon: Icons.calculate_outlined,
                      size: 56,
                      color: Color(0x552B856D),
                    ),
                  ),
                ),
                Positioned(
                  left: width * 0.12,
                  bottom: height * 0.06,
                  child: Transform.rotate(
                    angle: 0.1,
                    child: const _Doodle(
                      icon: Icons.lightbulb_outline_rounded,
                      size: 50,
                      color: Color(0x55D39A38),
                    ),
                  ),
                ),
                Positioned(
                  right: width * 0.12,
                  bottom: height * 0.05,
                  child: Transform.rotate(
                    angle: -0.12,
                    child: const _Doodle(
                      icon: Icons.science_outlined,
                      size: 54,
                      color: Color(0x5528688F),
                    ),
                  ),
                ),
                Positioned(
                  left: width * 0.04,
                  top: height * 0.25,
                  child: Transform.rotate(
                    angle: -0.18,
                    child: const _Doodle(
                      icon: Icons.star_rounded,
                      size: 38,
                      color: Color(0x55D68162),
                    ),
                  ),
                ),
                Positioned(
                  right: width * 0.04,
                  top: height * 0.25,
                  child: Transform.rotate(
                    angle: 0.16,
                    child: const _Doodle(
                      icon: Icons.book_outlined,
                      size: 48,
                      color: Color(0x5528688F),
                    ),
                  ),
                ),
                Positioned(
                  left: width * 0.06,
                  bottom: height * 0.25,
                  child: Transform.rotate(
                    angle: 0.14,
                    child: const _Doodle(
                      icon: Icons.edit_rounded,
                      size: 44,
                      color: Color(0x552B856D),
                    ),
                  ),
                ),
                Positioned(
                  right: width * 0.06,
                  bottom: height * 0.24,
                  child: Transform.rotate(
                    angle: -0.16,
                    child: const _Doodle(
                      icon: Icons.school_rounded,
                      size: 46,
                      color: Color(0x55D39A38),
                    ),
                  ),
                ),
                _FallingBook(
                  animation: _controller,
                  width: width,
                  height: height,
                  left: 0.08,
                  size: 42,
                  phase: 0.15,
                  speed: 0.72,
                  color: const Color(0x7728688F),
                  icon: Icons.menu_book_rounded,
                  key: const Key('falling-book-0'),
                ),
                _FallingBook(
                  animation: _controller,
                  width: width,
                  height: height,
                  left: 0.28,
                  size: 36,
                  phase: 0.62,
                  speed: 0.96,
                  color: const Color(0x77D68162),
                  icon: Icons.book_outlined,
                  key: const Key('falling-book-1'),
                ),
                _FallingBook(
                  animation: _controller,
                  width: width,
                  height: height,
                  left: 0.48,
                  size: 46,
                  phase: 0.38,
                  speed: 0.78,
                  color: const Color(0x77D39A38),
                  icon: Icons.menu_book_rounded,
                  key: const Key('falling-book-2'),
                ),
                _FallingBook(
                  animation: _controller,
                  width: width,
                  height: height,
                  left: 0.69,
                  size: 38,
                  phase: 0.84,
                  speed: 1,
                  color: const Color(0x772B856D),
                  icon: Icons.book_outlined,
                  key: const Key('falling-book-3'),
                ),
                _FallingBook(
                  animation: _controller,
                  width: width,
                  height: height,
                  left: 0.9,
                  size: 44,
                  phase: 0.05,
                  speed: 0.82,
                  color: const Color(0x7728688F),
                  icon: Icons.menu_book_rounded,
                  key: const Key('falling-book-4'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FallingBook extends StatelessWidget {
  const _FallingBook({
    super.key,
    required this.animation,
    required this.width,
    required this.height,
    required this.left,
    required this.size,
    required this.phase,
    required this.speed,
    required this.color,
    required this.icon,
  });

  final Animation<double> animation;
  final double width;
  final double height;
  final double left;
  final double size;
  final double phase;
  final double speed;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: _Doodle(icon: icon, size: size, color: color, key: key),
      builder: (context, child) {
        final progress = (animation.value * speed + phase) % 1;
        return Positioned(
          left: width * left + (progress - 0.5) * 18,
          top: (height + size) * progress - size,
          child: Transform.rotate(
            angle: (progress - 0.5) * 0.5,
            child: child,
          ),
        );
      },
    );
  }
}

class _Doodle extends StatelessWidget {
  const _Doodle({super.key, required this.icon, required this.size, required this.color});

  final IconData icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Icon(icon, size: size, color: color);
  }
}
