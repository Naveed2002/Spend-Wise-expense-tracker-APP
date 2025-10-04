import 'dart:math' as math;
import 'package:flutter/material.dart';

class DonutChartSegment {
  final String label;
  final double value;
  final Color color;
  final IconData icon;
  final int transactionCount;

  DonutChartSegment({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.transactionCount = 0,
  });
}

class DonutChart extends StatefulWidget {
  final List<DonutChartSegment> segments;
  final Function(int index)? onSegmentTap;
  final double size;
  final double strokeWidth;

  const DonutChart({
    super.key,
    required this.segments,
    this.onSegmentTap,
    this.size = 200,
    this.strokeWidth = 20,
  });

  @override
  State<DonutChart> createState() => _DonutChartState();
}

class _DonutChartState extends State<DonutChart>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = -1;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleSegmentTap(int index) {
    setState(() {
      if (_selectedIndex == index) {
        _selectedIndex = -1;
        _animationController.reverse();
      } else {
        _selectedIndex = index;
        _animationController.forward();
      }
    });
    widget.onSegmentTap?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.segments.fold(
      0.0,
      (sum, segment) => sum + segment.value,
    );

    if (total == 0) {
      return Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF25213A),
        ),
        child: const Center(
          child: Text('No data', style: TextStyle(color: Color(0xFFB5B0D0))),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Simplified donut chart with pop-out effect
        SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(widget.size, widget.size),
                painter: AnimatedDonutChartPainter(
                  segments: widget.segments,
                  total: total,
                  selectedIndex: _selectedIndex,
                  strokeWidth: widget.strokeWidth,
                  scale: _scaleAnimation.value,
                ),
              ),
              // Center display
              Container(
                width: widget.size - widget.strokeWidth * 2 - 10,
                height: widget.size - widget.strokeWidth * 2 - 10,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF1A162D),
                ),
                child: Center(
                  child:
                      _selectedIndex >= 0
                          ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'LKR ${widget.segments[_selectedIndex].value.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              Text(
                                '${(widget.segments[_selectedIndex].value / total * 100).toStringAsFixed(1)}%',
                                style: const TextStyle(
                                  color: Color(0xFFB5B0D0),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          )
                          : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'LKR ${total.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const Text(
                                'Total',
                                style: TextStyle(
                                  color: Color(0xFFB5B0D0),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Simplified legend list
        _buildLegendList(),
      ],
    );
  }

  Widget _buildLegendList() {
    final total = widget.segments.fold(
      0.0,
      (sum, segment) => sum + segment.value,
    );

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF25213A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          for (int i = 0; i < widget.segments.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                color: Color(0xFF3A3550),
                indent: 16,
                endIndent: 16,
              ),
            _buildLegendItem(i, total),
          ],
        ],
      ),
    );
  }

  Widget _buildLegendItem(int index, double total) {
    final segment = widget.segments[index];
    final percentage = total > 0 ? (segment.value / total * 100) : 0;
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => _handleSegmentTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: isSelected ? segment.color.withOpacity(0.1) : Colors.transparent,
        child: Row(
          children: [
            // Color indicator
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: segment.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            // Category name
            Expanded(
              child: Text(
                segment.label,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
            // Percentage and amount
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'LKR ${segment.value.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: TextStyle(color: segment.color, fontSize: 14),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class AnimatedDonutChartPainter extends CustomPainter {
  final List<DonutChartSegment> segments;
  final double total;
  final int selectedIndex;
  final double strokeWidth;
  final double scale;

  AnimatedDonutChartPainter({
    required this.segments,
    required this.total,
    required this.selectedIndex,
    required this.strokeWidth,
    required this.scale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (total == 0) return;

    // Apply scale transformation
    final center = Offset(size.width / 2, size.height / 2);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    canvas.translate(-center.dx, -center.dy);

    final radius = (size.shortestSide - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    var startAngle = -90.0 * (math.pi / 180); // Start from top

    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.butt;

    // Draw each segment
    for (int i = 0; i < segments.length; i++) {
      final segment = segments[i];
      final sweepAngle = (segment.value / total) * 360 * (math.pi / 180);

      paint.color = segment.color;

      // Slightly extend selected segment
      final drawRect =
          i == selectedIndex
              ? Rect.fromCircle(center: center, radius: radius + 2)
              : rect;

      canvas.drawArc(drawRect, startAngle, sweepAngle, false, paint);

      startAngle += sweepAngle;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
