import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/showcase_pointer.dart';
import 'showcase_controller.dart';

class ShowcasePointerWidget extends StatefulWidget {
  const ShowcasePointerWidget({
    required this.config,
    required this.showcaseController,
    required this.targetRect,
    required this.screenSize,
    super.key,
  });

  final ShowcasePointerConfig config;
  final ShowcaseController showcaseController;
  final Rect targetRect;
  final Size screenSize;

  @override
  State<ShowcasePointerWidget> createState() => _ShowcasePointerWidgetState();
}

class _ShowcasePointerWidgetState extends State<ShowcasePointerWidget>
    with TickerProviderStateMixin {
  static const double _fallbackSwipeTravel = 108;
  static const double _overlayIconBoxSize = 120;
  static const double _overlayPadding = 20;

  late final AnimationController _gestureController;
  bool _isDisposed = false;

  ShowcasePointerConfig get _config => widget.config;

  @override
  void initState() {
    super.initState();
    _gestureController = AnimationController(
      duration: _config.swipeCycleDuration,
      vsync: this,
    )..addStatusListener(_handleGestureAnimationStatus);

    _gestureController.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant ShowcasePointerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.swipeCycleDuration != _config.swipeCycleDuration) {
      _gestureController.duration = _config.swipeCycleDuration;
    }
  }

  void _handleGestureAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || _isDisposed) return;
    _gestureController.forward(from: 0);
  }

  void _handlePointerDown() {
    unawaited(_completeStep());
  }

  Future<void> _completeStep() async {
    if (_isDisposed) return;

    _gestureController.stop();

    if (!mounted || _isDisposed) return;
    widget.showcaseController.showcaseView.completed(
      widget.showcaseController.config.showcaseKey,
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    _gestureController
      ..removeStatusListener(_handleGestureAnimationStatus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseOffset = _baseOffsetForTarget();

    return Positioned.fill(
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _handlePointerDown(),
        child: AnimatedBuilder(
          animation: _gestureController,
          builder: (context, _) {
            final gestureOffset = _gestureOffset(widget.targetRect.size);
            final compositionOpacity = _config.animateOpacity
                ? 1 - (_gestureController.value * 0.3)
                : 1.0;

            return Transform.translate(
              offset: baseOffset + gestureOffset,
              child: Center(
                child: Opacity(
                  opacity: compositionOpacity,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      if (_config.message != null)
                        Transform.translate(
                          offset: _messageOffset(context),
                          child: Padding(
                            padding: const EdgeInsets.all(_overlayPadding),
                            child: _wrapMessage(context),
                          ),
                        ),
                      if (_config.showHandAnimation)
                        Transform.rotate(
                          angle: _config.iconRotationDegrees * math.pi / 180,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: _overlayIconBoxSize,
                              maxHeight: _overlayIconBoxSize,
                            ),
                            child: Center(
                              child:
                                  _config.customIcon ?? _buildDefaultIcon(),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Offset _baseOffsetForTarget() {
    const maxOffset = (_overlayIconBoxSize / 2) + _overlayPadding;

    var offsetX = widget.targetRect.left +
        (widget.targetRect.width / 2) -
        (widget.screenSize.width / 2);
    var offsetY = widget.targetRect.top +
        (widget.targetRect.height / 2) -
        (widget.screenSize.height / 2);

    if (!_config.limitToChildBounds) {
      offsetX = offsetX.clamp(-maxOffset, maxOffset);
      offsetY = offsetY.clamp(-maxOffset, maxOffset);
    }

    final iconLeft =
        widget.screenSize.width / 2 + offsetX - (_overlayIconBoxSize / 2);
    final iconTop =
        widget.screenSize.height / 2 + offsetY - (_overlayIconBoxSize / 2);
    final iconRight = iconLeft + _overlayIconBoxSize;
    final iconBottom = iconTop + _overlayIconBoxSize;

    if (iconLeft < _overlayPadding) {
      offsetX += _overlayPadding - iconLeft;
    }
    if (iconRight > widget.screenSize.width - _overlayPadding) {
      offsetX -= iconRight - (widget.screenSize.width - _overlayPadding);
    }
    if (iconTop < _overlayPadding) {
      offsetY += _overlayPadding - iconTop;
    }
    if (iconBottom > widget.screenSize.height - _overlayPadding) {
      offsetY -= iconBottom - (widget.screenSize.height - _overlayPadding);
    }

    return Offset(offsetX, offsetY);
  }

  Offset _messageOffset(BuildContext context) {
    final alignment =
        _config.messageAlignment.resolve(Directionality.of(context));
    final horizontalDistance = _config.iconSize * 1.6 + 16;
    final verticalDistance = _config.iconSize * 1.6 + 16;
    return Offset(
          alignment.x * horizontalDistance,
          alignment.y * verticalDistance,
        ) +
        _config.messageOffset;
  }

  Offset _gestureOffset(Size? targetSize) {
    final swipeFactor = _config.swipeTraversePercent / 100;
    final horizontalTravel =
        ((targetSize?.width ?? _fallbackSwipeTravel) * swipeFactor)
            .clamp(0, double.infinity);
    final verticalTravel =
        ((targetSize?.height ?? _fallbackSwipeTravel) * swipeFactor)
            .clamp(0, double.infinity);
    final t = _gestureController.value;

    switch (_config.gesture) {
      case ShowcasePointerGestureType.swipeHorizontal:
        return Offset((horizontalTravel / 2) * math.sin(t * 2 * math.pi), 0);
      case ShowcasePointerGestureType.swipeVertical:
        return Offset(0, (verticalTravel / 2) * math.sin(t * 2 * math.pi));
      case ShowcasePointerGestureType.swipeLeft:
        return Offset(
          horizontalTravel / 2 -
              horizontalTravel * Curves.easeInOut.transform(t),
          0,
        );
      case ShowcasePointerGestureType.swipeRight:
        return Offset(
          -horizontalTravel / 2 +
              horizontalTravel * Curves.easeInOut.transform(t),
          0,
        );
      case ShowcasePointerGestureType.swipeUp:
        return Offset(
          0,
          verticalTravel / 2 - verticalTravel * Curves.easeInOut.transform(t),
        );
      case ShowcasePointerGestureType.swipeDown:
        return Offset(
          0,
          -verticalTravel / 2 + verticalTravel * Curves.easeInOut.transform(t),
        );
      case ShowcasePointerGestureType.tap:
        return Offset(0, 10 * Curves.elasticIn.transform(t));
      case ShowcasePointerGestureType.longPress:
        return Offset(0, 5 * Curves.easeInOut.transform(t));
    }
  }

  Widget _wrapMessage(BuildContext context) {
    final defaultStyle = DefaultTextStyle.of(context).style.copyWith(
          decoration: TextDecoration.none,
        );
    return DefaultTextStyle.merge(
      style: defaultStyle,
      child: IconTheme.merge(
        data: const IconThemeData(),
        child: _config.message!,
      ),
    );
  }

  IconData _iconForGesture() {
    switch (_config.gesture) {
      case ShowcasePointerGestureType.swipeLeft:
      case ShowcasePointerGestureType.swipeRight:
      case ShowcasePointerGestureType.swipeHorizontal:
      case ShowcasePointerGestureType.swipeUp:
      case ShowcasePointerGestureType.swipeDown:
      case ShowcasePointerGestureType.swipeVertical:
        return Icons.swipe;
      case ShowcasePointerGestureType.tap:
      case ShowcasePointerGestureType.longPress:
        return Icons.touch_app;
    }
  }

  Widget _buildDefaultIcon() {
    final iconData = _iconForGesture();
    final baseIcon = Icon(
      iconData,
      size: _config.iconSize,
      color: _config.iconColor ?? Colors.white,
    );

    Widget outlined(double dx, double dy) => Transform.translate(
          offset: Offset(dx, dy),
          child: Icon(
            iconData,
            size: _config.iconSize,
            color: _config.iconOutlineColor ?? const Color(0xDD000000),
          ),
        );

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        IgnorePointer(
          child: Container(
            width: _config.iconSize * 0.72,
            height: _config.iconSize * 0.72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _config.iconShadowColor ?? const Color(0x6E000000),
                  blurRadius: _config.iconSize * 0.34,
                  spreadRadius: _config.iconSize * 0.12,
                  offset: Offset(
                    _config.iconSize * 0.1,
                    _config.iconSize * 0.14,
                  ),
                ),
              ],
            ),
          ),
        ),
        outlined(-1.5, 0),
        outlined(1.5, 0),
        outlined(0, -1.5),
        outlined(0, 1.5),
        baseIcon,
      ],
    );
  }
}
