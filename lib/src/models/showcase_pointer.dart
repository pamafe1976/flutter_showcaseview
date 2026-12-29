import 'package:flutter/widgets.dart';

enum ShowcaseStepType { tooltip, pointer, combined }

enum ShowcasePointerGestureType {
  swipeLeft,
  swipeRight,
  swipeUp,
  swipeDown,
  swipeHorizontal,
  swipeVertical,
  tap,
  longPress,
}

class ShowcasePointerConfig {
  const ShowcasePointerConfig({
    this.gesture = ShowcasePointerGestureType.swipeRight,
    this._swipeCycleDuration = const Duration(seconds: 1),
    this.swipeTraversePercent = 60,
    this.iconSize = 60,
    this.iconColor,
    this.iconOutlineColor,
    this.iconShadowColor,
    this.iconRotationDegrees = 0,
    this.animateOpacity = false,
    this.showHandAnimation = true,
    this.message,
    this.messageAlignment = Alignment.topCenter,
    this.messageOffset = Offset.zero,
    this.customIcon,
    this.limitToChildBounds = false,
  }) : assert(
         swipeTraversePercent >= 0 && swipeTraversePercent <= 100,
         'swipeTraversePercent must be between 0 and 100',
       );

  final ShowcasePointerGestureType gesture;
  final Duration _swipeCycleDuration;
  final double swipeTraversePercent;
  final double iconSize;
  final Color? iconColor;
  final Color? iconOutlineColor;
  final Color? iconShadowColor;
  final double iconRotationDegrees;
  final bool animateOpacity;
  final bool showHandAnimation;
  final Widget? message;
  final AlignmentGeometry messageAlignment;
  final Offset messageOffset;
  final Widget? customIcon;
  final bool limitToChildBounds;

  // Dart no admite comparar duraciones en un constructor const.
  Duration get swipeCycleDuration {
    if (_swipeCycleDuration <= Duration.zero) {
      throw ArgumentError.value(
        _swipeCycleDuration,
        'swipeCycleDuration',
        'La duración del gesto debe ser positiva',
      );
    }
    return _swipeCycleDuration;
  }
}
