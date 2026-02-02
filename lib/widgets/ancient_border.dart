import 'package:flutter/material.dart';
import 'package:personal_profile/theme/app_theme.dart';

class AncientBorder extends StatelessWidget {
  final Widget child;
  final bool showCornerDecor;
  final Color? borderColor;

  const AncientBorder({
    super.key,
    required this.child,
    this.showCornerDecor = true,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = borderColor ?? AppTheme.woodBrown;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05), // Subtle background fill
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1), // Outer subtle border
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05), 
            blurRadius: 15, 
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(6), // Gap between outer and inner border
      child: Stack(
        children: [
          // Inner main border container
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: color, width: 2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
               borderRadius: BorderRadius.circular(6),
               child: child,
            ),
          ),
          
          if (showCornerDecor) ...[
            // Top Left Corner
            Positioned(
              top: 0,
              left: 0,
              child: _buildCorner(isTop: true, isLeft: true, color: color),
            ),
             // Top Right Corner
            Positioned(
              top: 0,
              right: 0,
              child: _buildCorner(isTop: true, isLeft: false, color: color),
            ),
             // Bottom Left Corner
            Positioned(
              bottom: 0,
              left: 0,
              child: _buildCorner(isTop: false, isLeft: true, color: color),
            ),
             // Bottom Right Corner
            Positioned(
              bottom: 0,
              right: 0,
              child: _buildCorner(isTop: false, isLeft: false, color: color),
            ),
             // Cloud/Pattern decorations
            Positioned(
              top: -2,
              left: 20,
              right: 20,
              child: Center(
                child: Container(
                  width: 40, 
                  height: 4, 
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
             Positioned(
              bottom: -2,
              left: 20,
              right: 20,
              child: Center(
                child: Container(
                  width: 40, 
                  height: 4, 
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildCorner({required bool isTop, required bool isLeft, required Color color}) {
    // Elegant corner bracket
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: Colors.transparent,
        border: Border(
          top: isTop ? BorderSide(color: color, width: 4) : BorderSide.none,
          bottom: !isTop ? BorderSide(color: color, width: 4) : BorderSide.none,
          left: isLeft ? BorderSide(color: color, width: 4) : BorderSide.none,
          right: !isLeft ? BorderSide(color: color, width: 4) : BorderSide.none,
        ),
      ),
    );
  }
}
