import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/campus_data.dart';
import '../logic/pathfinding.dart';
import '../painters/path_painter.dart';
import '../widgets/building_widget.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  static const double _overlayMaxWidth = 860;

  String? _source;
  String? _destination;
  List<String> _path = [];
  bool _showControls = false;
  bool _isJourneyAnimating = false;

  late final AnimationController _pathAnimationController;
  late final Animation<double> _pathAnimation;

  final TransformationController _transformationController = TransformationController();
  final GlobalKey _mapViewportKey = GlobalKey();
  AnimationController? _cameraAnimationController;

  @override
  void initState() {
    super.initState();
    _pathAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pathAnimation = CurvedAnimation(
      parent: _pathAnimationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _cameraAnimationController?.dispose();
    _pathAnimationController.dispose();
    _transformationController.dispose();
    super.dispose();
  }

  Size _viewportSize() {
    final box = _mapViewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize) {
      return box.size;
    }
    return MediaQuery.of(context).size;
  }

  Matrix4 _matrixForFocus(Offset target, {required double scale}) {
    final viewport = _viewportSize();
    return Matrix4.identity()
      ..translateByDouble(
        viewport.width / 2 - target.dx * scale,
        viewport.height / 2 - target.dy * scale,
        0,
        1,
      )
      ..scaleByDouble(scale, scale, 1, 1);
  }

  Matrix4 _matrixForBounds(
    List<Offset> points, {
    double paddingX = 180,
    double paddingY = 220,
    double minScale = 0.14,
    double maxScale = 1.2,
  }) {
    var minX = double.infinity;
    var minY = double.infinity;
    var maxX = double.negativeInfinity;
    var maxY = double.negativeInfinity;

    for (final p in points) {
      if (p.dx < minX) minX = p.dx;
      if (p.dy < minY) minY = p.dy;
      if (p.dx > maxX) maxX = p.dx;
      if (p.dy > maxY) maxY = p.dy;
    }

    minX -= paddingX;
    maxX += paddingX;
    minY -= paddingY;
    maxY += paddingY;

    final width = (maxX - minX).clamp(1.0, double.infinity);
    final height = (maxY - minY).clamp(1.0, double.infinity);
    final viewport = _viewportSize();
    final scaleX = viewport.width / width;
    final scaleY = viewport.height / height;
    var scale = math.min(scaleX, scaleY).clamp(minScale, maxScale);

    final center = Offset(minX + width / 2, minY + height / 2);
    return _matrixForFocus(center, scale: scale);
  }

  Future<void> _animateCameraTo(
    Matrix4 target, {
    required Duration duration,
    Curve curve = Curves.easeInOutCubic,
  }) async {
    _cameraAnimationController?.stop(canceled: true);
    final controller = AnimationController(vsync: this, duration: duration);
    _cameraAnimationController = controller;

    final tween = Matrix4Tween(
      begin: _transformationController.value,
      end: target,
    );
    final animation = CurvedAnimation(parent: controller, curve: curve);

    animation.addListener(() {
      _transformationController.value = tween.evaluate(animation);
    });

    try {
      await controller.forward();
    } on TickerCanceled {
      // Ignore animation cancellation during rapid route changes.
    } finally {
      if (_cameraAnimationController == controller) {
        _cameraAnimationController = null;
      }
      controller.dispose();
    }
  }

  Future<void> _playRouteInSync(
    List<Offset> points,
    Duration totalDuration,
  ) async {
    if (points.length < 2) return;

    final cumulative = <double>[0];
    double totalLength = 0;
    for (var i = 0; i < points.length - 1; i++) {
      final dx = points[i + 1].dx - points[i].dx;
      final dy = points[i + 1].dy - points[i].dy;
      final length = math.sqrt(dx * dx + dy * dy);
      totalLength += length;
      cumulative.add(totalLength);
    }
    if (totalLength == 0) return;

    _cameraAnimationController?.stop(canceled: true);
    final controller = AnimationController(vsync: this, duration: totalDuration);
    _cameraAnimationController = controller;

    final animation = CurvedAnimation(parent: controller, curve: Curves.linear);
    final startScale = 1.5;
    final endScale = 1.14;

    _pathAnimationController
      ..duration = totalDuration
      ..forward(from: 0);

    animation.addListener(() {
      final t = animation.value.clamp(0.0, 1.0);
      final targetDistance = totalLength * t;

      var segmentIndex = 0;
      for (var i = 0; i < cumulative.length - 1; i++) {
        if (targetDistance <= cumulative[i + 1]) {
          segmentIndex = i;
          break;
        }
      }

      final segStart = points[segmentIndex];
      final segEnd = points[segmentIndex + 1];
      final segDistance = cumulative[segmentIndex + 1] - cumulative[segmentIndex];
      final localT = segDistance == 0
          ? 0.0
          : ((targetDistance - cumulative[segmentIndex]) / segDistance)
              .clamp(0.0, 1.0);

      final focus = Offset(
        segStart.dx + (segEnd.dx - segStart.dx) * localT,
        segStart.dy + (segEnd.dy - segStart.dy) * localT,
      );
      final scale = startScale + (endScale - startScale) * t;

      _transformationController.value = _matrixForFocus(focus, scale: scale);
    });

    try {
      await controller.forward();
    } on TickerCanceled {
      // Ignore cancellation when user starts another action.
    } finally {
      if (_cameraAnimationController == controller) {
        _cameraAnimationController = null;
      }
      controller.dispose();
    }
  }

  Future<void> _playJourneyAnimation() async {
    if (_isJourneyAnimating || _path.isEmpty) return;

    final points = _path
        .map((name) => roomPositions[name])
        .whereType<Offset>()
        .toList();
    if (points.isEmpty) return;

    _isJourneyAnimating = true;
    try {
      const routeDuration = Duration(milliseconds: 4500);

      await _animateCameraTo(
        _matrixForFocus(
          Offset(canvasWidth / 2, canvasHeight / 2),
          scale: 0.14,
        ),
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOut,
      );

      await _animateCameraTo(
        _matrixForFocus(points.first, scale: 1.55),
        duration: const Duration(milliseconds: 620),
        curve: Curves.easeInOut,
      );

      await _playRouteInSync(points, routeDuration);

      await _animateCameraTo(
        _matrixForBounds(
          points,
          paddingX: 220,
          paddingY: 260,
          minScale: 0.14,
          maxScale: 1.0,
        ),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOutCubic,
      );
    } finally {
      _isJourneyAnimating = false;
    }
  }

  void _onNodeTap(String room) {
    if (_source == null) {
      setState(() => _source = room);
    } else if (_source != room && _destination == null) {
      setState(() => _destination = room);
      _findRoute();
    } else if (_source != null && _destination != null) {
      // Third tap: clear and start a new selection
      _clearRoute();
      setState(() => _source = room);
    }
  }

  Future<void> _findRoute() async {
    if (_source == null || _destination == null) {
      _showSnackBar('Please select both source and destination');
      return;
    }
    if (_source == _destination) {
      _showSnackBar('Source and destination are the same');
      return;
    }

    setState(() {
      _path = findShortestPath(_source!, _destination!);
    });

    if (_path.isEmpty) {
      _showSnackBar('No path found between selected rooms');
    } else {
      setState(() {
        _showControls = false;
      });
      _pathAnimationController.reset();
      await _playJourneyAnimation();
    }
  }

  void _clearRoute() {
    setState(() {
      _source = null;
      _destination = null;
      _path = [];
      _showControls = false;
    });
    _pathAnimationController.reset();
    _cameraAnimationController?.stop(canceled: true);
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  void _swapSourceDest() {
    setState(() {
      final tmp = _source;
      _source = _destination;
      _destination = tmp;
      _path = [];
    });
    _pathAnimationController.reset();
  }

  Future<String?> _pickRoom(String title, String? current) async {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _RoomPicker(title: title, current: current),
    );
  }

  // ─── BUILD ────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.location_on, size: 20),
            SizedBox(width: 8),
            Text(
              'Campus Navigator',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
            ),
          ],
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF0D47A1),
                Color(0xFF1565C0),
                Color(0xFF1E88E5), // Light mode gradient
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _overlayMaxWidth),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: _showControls
                      ? _buildRoutePlannerBar()
                      : _buildPlannerSearchBar(),
                ),
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: SizedBox(
                    key: _mapViewportKey,
                    child: InteractiveViewer(
                      transformationController: _transformationController,
                      constrained: false,
                      boundaryMargin: const EdgeInsets.all(160),
                      minScale: 0.1,
                      maxScale: 4.0,
                      child: Container(
                        width: canvasWidth,
                        height: canvasHeight,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF8F9FB),
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            CustomPaint(
                              size: const Size(canvasWidth, canvasHeight),
                              painter: _GridPainter(),
                            ),
                            const FloorSeparator(
                              y: 650,
                              width: canvasWidth,
                              label: '── STAIRCASE ZONE (F ↔ S) ──',
                            ),
                            const FloorSeparator(
                              y: 1250,
                              width: canvasWidth,
                              label: '── STAIRCASE ZONE (S ↔ T) ──',
                            ),
                            const BlockLabel(
                              label: 'F BLOCK (1st Floor)',
                              position: Offset(1800, 100),
                              color: Color(0xFF1565C0),
                            ),
                            const BlockLabel(
                              label: 'S BLOCK (2nd Floor)',
                              position: Offset(1800, 680),
                              color: Color(0xFFE65100),
                            ),
                            const BlockLabel(
                              label: 'T BLOCK (3rd Floor)',
                              position: Offset(1800, 1275),
                              color: Color(0xFF2E7D32),
                            ),
                            AnimatedBuilder(
                              animation: _pathAnimation,
                              builder: (context, child) {
                                return CustomPaint(
                                  size: const Size(canvasWidth, canvasHeight),
                                  painter: PathPainter(
                                    path: _path,
                                    progress: _pathAnimation.value,
                                  ),
                                );
                              },
                            ),
                            ...roomPositions.keys.map((room) {
                              return BuildingNode(
                                name: room,
                                isStart: room == _source,
                                isEnd: room == _destination,
                                isOnPath: _path.contains(room) &&
                                    room != _source &&
                                    room != _destination,
                                onTap: () => _onNodeTap(room),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (_path.isNotEmpty)
                  Positioned.fill(
                    child: SafeArea(
                      top: false,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: DraggableScrollableSheet(
                          initialChildSize: 0.11,
                          minChildSize: 0.11,
                          maxChildSize: 0.5,
                          snap: true,
                          snapSizes: const [0.11, 0.5],
                          builder: (context, scrollController) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: _overlayMaxWidth,
                                  ),
                                  child: _buildStepsPanel(
                                    scrollController: scrollController,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── CONTROL CARD ─────────────────────────────────────────────
  Widget _buildPlannerSearchBar() {
    return Container(
      key: const ValueKey('planner-search-bar'),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _showControls = true),
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF9FBFF), Color(0xFFF2F7FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFFB9D2F3),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0D47A1).withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1565C0),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child:
                      const Icon(Icons.search, size: 13, color: Colors.white),
                ),
                const SizedBox(width: 9),
                const Text(
                  'Plan route from source to destination',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A2D4A),
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1565C0).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Tap',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0D47A1),
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoutePlannerBar() {
    return Container(
      key: const ValueKey('planner-expanded-bar'),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context)
              .colorScheme
              .outlineVariant
              .withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildRoomSelector(
              icon: Icons.trip_origin,
              iconColor: const Color(0xFF4CAF50),
              hint: '',
              label: 'From',
              value: _source,
              onTap: () async {
                final r = await _pickRoom('Select Source', _source);
                if (r != null) setState(() => _source = r);
              },
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 34,
            height: 34,
            child: IconButton(
              onPressed: _swapSourceDest,
              icon: const Icon(Icons.swap_horiz_rounded, size: 17),
              tooltip: 'Swap',
              style: IconButton.styleFrom(
                backgroundColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                foregroundColor: Theme.of(context).colorScheme.onSurface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
                padding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _buildRoomSelector(
              icon: Icons.location_on,
              iconColor: const Color(0xFFF44336),
              hint: '',
              label: 'To',
              value: _destination,
              onTap: () async {
                final r = await _pickRoom('Select Destination', _destination);
                if (r != null) setState(() => _destination = r);
              },
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 34,
            height: 34,
            child: IconButton.filled(
              onPressed: _findRoute,
              tooltip: 'Find route',
              icon: const Icon(Icons.navigation_rounded, size: 16),
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
                padding: EdgeInsets.zero,
              ),
            ),
          ),
          if (_path.isNotEmpty || _source != null || _destination != null) ...[
            const SizedBox(width: 6),
            SizedBox(
              width: 34,
              height: 34,
              child: IconButton.filled(
                onPressed: _clearRoute,
                tooltip: 'Clear route',
                icon: const Icon(Icons.clear, size: 15),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFEF5350),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                  padding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
          const SizedBox(width: 6),
          SizedBox(
            width: 34,
            height: 34,
            child: IconButton(
              onPressed: () => setState(() => _showControls = false),
              tooltip: 'Collapse planner',
              icon: const Icon(Icons.close_rounded, size: 16),
              style: IconButton.styleFrom(
                backgroundColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                foregroundColor: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.72),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
                padding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomSelector({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String hint,
    required String? value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest
              .withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Theme.of(context)
                .colorScheme
                .outlineVariant
                .withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: iconColor, size: 10),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: RichText(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '$label: ',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.7),
                      ),
                    ),
                    TextSpan(
                      text: value ?? hint,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                            value != null ? FontWeight.w600 : FontWeight.w400,
                        color: value != null
                            ? Theme.of(context).colorScheme.onSurface
                            : Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              size: 16,
              color:
                  Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
            ),
          ],
        ),
      ),
    );
  }

  // ─── STEPS PANEL ──────────────────────────────────────────────
  Widget _buildStepsPanel({required ScrollController scrollController}) {
    // Count staircases in path
    final stairs = _path.where((r) => isStaircase(r)).length;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: CustomScrollView(
          controller: scrollController,
          physics: const ClampingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 10),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.directions_walk,
                            color: Color(0xFF1565C0)),
                        const SizedBox(width: 8),
                        Text(
                          'Route  •  ${_path.length - 1} steps',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const Spacer(),
                        if (stairs > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF5722)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.stairs,
                                    size: 12, color: Color(0xFFE65100)),
                                const SizedBox(width: 4),
                                Text(
                                  '$stairs',
                                  style: const TextStyle(
                                    color: Color(0xFFE65100),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF4CAF50).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${_path.length - 1} hops',
                            style: const TextStyle(
                              color: Color(0xFF2E7D32),
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                ],
              ),
            ),
            SliverList.builder(
              itemCount: _path.length,
              itemBuilder: (context, i) {
                final room = _path[i];
                final isFirst = i == 0;
                final isLast = i == _path.length - 1;
                final isStair = isStaircase(room);
                final subtitle = classroomNames[room];

                return ListTile(
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  leading: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isFirst
                          ? const Color(0xFF4CAF50)
                          : isLast
                              ? const Color(0xFFF44336)
                              : isStair
                                  ? const Color(0xFFFF5722)
                                  : const Color(0xFFFFC107),
                    ),
                    alignment: Alignment.center,
                    child: isStair
                        ? const Icon(Icons.stairs,
                            size: 14, color: Colors.white)
                        : Text(
                            '${i + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                  ),
                  title: Text(
                    room,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: isStair ? const Color(0xFFE65100) : null,
                    ),
                  ),
                  subtitle: Text(
                    isFirst
                        ? 'Start here'
                        : isLast
                            ? 'You have arrived!'
                            : isStair
                                ? 'Use staircase to change floor'
                                : subtitle ?? 'Continue',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey.shade600,
                    ),
                  ),
                );
              },
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

// ─── ROOM PICKER BOTTOM SHEET ─────────────────────────────────────
class _RoomPicker extends StatefulWidget {
  final String title;
  final String? current;

  const _RoomPicker({required this.title, this.current});

  @override
  State<_RoomPicker> createState() => _RoomPickerState();
}

class _RoomPickerState extends State<_RoomPicker> {
  String _query = '';

  Map<String, List<String>> get _groupedFiltered {
    final map = <String, List<String>>{
      'F Block': [],
      'S Block': [],
      'T Block': [],
      'Staircases': [],
      'Other': [],
    };

    final q = _query.toLowerCase();

    for (final r in allRoomNames) {
      bool matches = false;
      if (q.isEmpty) {
        matches = true;
      } else {
        if (r.toLowerCase().contains(q)) matches = true;
        final cn = classroomNames[r];
        if (cn != null && cn.toLowerCase().contains(q)) matches = true;
      }

      if (matches) {
        if (isStaircase(r)) {
          map['Staircases']!.add(r);
        } else {
          final b = blockOf(r);
          if (b == 'F') {
            map['F Block']!.add(r);
          } else if (b == 'S') {
            map['S Block']!.add(r);
          } else if (b == 'T') {
            map['T Block']!.add(r);
          } else {
            map['Other']!.add(r);
          }
        }
      }
    }

    // remove empty sections
    map.removeWhere((k, v) => v.isEmpty);
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.85;
    final groups = _groupedFiltered;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              widget.title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search rooms...',
                prefixIcon: const Icon(Icons.search, size: 20),
                filled: true,
                fillColor: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest
                    .withValues(alpha: 0.4),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: groups.keys.length,
              itemBuilder: (ctx, sectionIndex) {
                final sectionName = groups.keys.elementAt(sectionIndex);
                final rooms = groups[sectionName]!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Text(
                        sectionName.toUpperCase(),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          letterSpacing: 1.2,
                          color: sectionName.startsWith('F')
                              ? const Color(0xFF1565C0)
                              : sectionName.startsWith('S')
                                  ? const Color(0xFFE65100)
                                  : sectionName.startsWith('T')
                                      ? const Color(0xFF2E7D32)
                                      : Colors.grey.shade700,
                        ),
                      ),
                    ),
                    ...rooms.map((room) {
                      final cn = classroomNames[room];
                      final block = blockOf(room);
                      final isStair = isStaircase(room);
                      final selected = room == widget.current;

                      return ListTile(
                        dense: true,
                        selected: selected,
                        leading: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isStair
                                ? const Color(0xFFFFF3E0)
                                : block == 'F'
                                    ? const Color(0xFFE3F2FD)
                                    : block == 'S'
                                        ? const Color(0xFFFFF8E1)
                                        : const Color(0xFFE8F5E9),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            isStair
                                ? Icons.stairs
                                : block == 'F'
                                    ? Icons.looks_one
                                    : block == 'S'
                                        ? Icons.looks_two
                                        : Icons.looks_3,
                            size: 16,
                            color: isStair
                                ? const Color(0xFFE65100)
                                : block == 'F'
                                    ? const Color(0xFF1565C0)
                                    : block == 'S'
                                        ? const Color(0xFFE65100)
                                        : const Color(0xFF2E7D32),
                          ),
                        ),
                        title: Text(
                          room,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: isStair ? const Color(0xFFE65100) : null,
                          ),
                        ),
                        subtitle: cn != null
                            ? Text(cn,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                ))
                            : null,
                        trailing: selected
                            ? const Icon(Icons.check_circle,
                                color: Color(0xFF4CAF50), size: 20)
                            : null,
                        onTap: () => Navigator.pop(ctx, room),
                      );
                    }),
                    const Divider(),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── GRID PAINTER ─────────────────────────────────────────────────
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: 0.03)
      ..strokeWidth = 1;

    const spacing = 50.0;
    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => false;
}
