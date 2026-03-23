import 'package:flutter/material.dart';
import '../data/campus_data.dart';

/// A single room node rendered on the campus map.
class BuildingNode extends StatelessWidget {
  final String name;
  final bool isStart;
  final bool isEnd;
  final bool isOnPath;
  final VoidCallback? onTap;

  const BuildingNode({
    super.key,
    required this.name,
    this.isStart = false,
    this.isEnd = false,
    this.isOnPath = false,
    this.onTap,
  });

  Color _bgColor() {
    if (isStart) return const Color(0xFF4CAF50);
    if (isEnd) return const Color(0xFFF44336);
    if (isOnPath) return const Color(0xFFFFC107);
    if (isStaircase(name)) return const Color(0xFFFFF3E0);

    final block = blockOf(name);
    switch (block) {
      case 'F':
        return const Color(0xFFE3F2FD);
      case 'S':
        return const Color(0xFFFFF8E1);
      case 'T':
        return const Color(0xFFE8F5E9);
      case 'STAIR':
        return const Color(0xFFFFF3E0);
      default:
        return const Color(0xFFF5F5F5);
    }
  }

  Color _borderColor() {
    if (isStart) return const Color(0xFF2E7D32);
    if (isEnd) return const Color(0xFFC62828);
    if (isOnPath) return const Color(0xFFF57F17);
    if (isStaircase(name)) return const Color(0xFFFF5722);

    final block = blockOf(name);
    switch (block) {
      case 'F':
        return const Color(0xFF90CAF9);
      case 'S':
        return const Color(0xFFFFE082);
      case 'T':
        return const Color(0xFFA5D6A7);
      case 'STAIR':
        return const Color(0xFFFF8A65);
      default:
        return const Color(0xFFE0E0E0);
    }
  }

  Color _textColor() {
    if (isStart || isEnd) return Colors.white;
    return const Color(0xFF212121);
  }

  IconData _icon() {
    if (isStaircase(name)) return Icons.stairs;
    final cat = roomCategory(name);
    switch (cat) {
      case 'lab':
        return Icons.science;
      case 'dept':
        return Icons.school;
      case 'facility':
        return Icons.domain;
      case 'utility':
        return Icons.build;
      default:
        return Icons.meeting_room;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pos = roomPositions[name];
    if (pos == null) return const SizedBox.shrink();

    final isStair = isStaircase(name);
    final subtitle = classroomNames[name];
    final hasSubtitle = subtitle != null && !isStair;
    final icon = _icon();

    final width = isStair
        ? 46.0
        : hasSubtitle
            ? 108.0
            : (name.length > 5 ? 84.0 : 64.0);
    final height = isStair ? 46.0 : (hasSubtitle ? 54.0 : 36.0);

    return Positioned(
      left: pos.dx - width / 2,
      top: pos.dy - height / 2,
      child: Tooltip(
        message: subtitle != null ? '$name — $subtitle' : name,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                color: _bgColor(),
                borderRadius: BorderRadius.circular(isStair ? 23 : 10),
                border: Border.all(
                  color: _borderColor(),
                  width: isStair ? 2.6 : 1.6,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: isStair
                  ? Icon(Icons.stairs, size: 20, color: const Color(0xFFE65100))
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              icon,
                              size: 11,
                              color: _textColor().withValues(alpha: 0.85),
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                name,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: hasSubtitle ? 9.5 : 10,
                                  fontWeight: FontWeight.w800,
                                  color: _textColor(),
                                  height: 1.05,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        if (hasSubtitle)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              subtitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.w500,
                                color: _textColor().withValues(alpha: 0.74),
                                height: 1.1,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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

/// Large label for a block floor.
class BlockLabel extends StatelessWidget {
  final String label;
  final Offset position;
  final Color color;

  const BlockLabel({
    super.key,
    required this.label,
    required this.position,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: position.dx,
      top: position.dy,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.24)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: color,
            letterSpacing: 1.4,
          ),
        ),
      ),
    );
  }
}

/// Separator line between floors.
class FloorSeparator extends StatelessWidget {
  final double y;
  final double width;
  final String label;

  const FloorSeparator({
    super.key,
    required this.y,
    required this.width,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      top: y,
      child: SizedBox(
        width: width,
        height: 32,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 15,
              child: Container(
                height: 2,
                color: Colors.grey.withValues(alpha: 0.16),
              ),
            ),
            Positioned(
              left: 20,
              top: 0,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                color: const Color(0xFFF8F9FB),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade600,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
