import 'package:flutter/material.dart';

class ThemeToggleWidget extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggle;

  const ThemeToggleWidget({
    super.key,
    required this.isDark,
    required this.onToggle,
  });

  @override
  State<ThemeToggleWidget> createState() => _ThemeToggleWidgetState();
}

class _ThemeToggleWidgetState extends State<ThemeToggleWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );

    if (widget.isDark) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(ThemeToggleWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isDark != oldWidget.isDark) {
      if (widget.isDark) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onToggle,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Container(
            width: 60,
            height: 32,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: widget.isDark
                    ? [
                        const Color(0xFF1A202C),
                        const Color(0xFF2D3748),
                      ]
                    : [
                        const Color(0xFFE2E8F0),
                        const Color(0xFFF7FAFC),
                      ],
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.isDark
                      ? Colors.black.withValues(alpha: 0.4)
                      : Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Background Icons
                Positioned.fill(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Icon(
                        Icons.wb_sunny,
                        size: 14,
                        color: widget.isDark
                            ? Colors.white.withValues(alpha: 0.2)
                            : const Color(0xFFFFA726).withValues(alpha: 0.6),
                      ),
                      Icon(
                        Icons.nights_stay,
                        size: 14,
                        color: widget.isDark
                            ? const Color(0xFF60A5FA).withValues(alpha: 0.8)
                            : Colors.grey.withValues(alpha: 0.3),
                      ),
                    ],
                  ),
                ),

                // Animated Toggle Circle
                AnimatedAlign(
                  alignment: widget.isDark
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOutCubic,
                  child: Container(
                    width: 26,
                    height: 26,
                    margin: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: widget.isDark
                            ? [
                                const Color(0xFF4299E1),
                                const Color(0xFF3182CE),
                              ]
                            : [
                                const Color(0xFFFFA726),
                                const Color(0xFFFF9800),
                              ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: widget.isDark
                              ? const Color(0xFF4299E1).withValues(alpha: 0.5)
                              : const Color(0xFFFFA726).withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        transitionBuilder: (child, animation) {
                          return ScaleTransition(
                            scale: animation,
                            child: RotationTransition(
                              turns: animation,
                              child: child,
                            ),
                          );
                        },
                        child: Icon(
                          widget.isDark ? Icons.nights_stay : Icons.wb_sunny,
                          key: ValueKey(widget.isDark),
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
