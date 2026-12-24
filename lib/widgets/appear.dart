import 'package:flutter/material.dart';

/// Анимация появления: элемент проявляется и поднимается на своё место.
/// [order] задаёт очередь, чтобы карточки списка выезжали друг за другом.
class Appear extends StatelessWidget {
  const Appear({super.key, this.order = 0, required this.child});

  final int order;
  final Widget child;

  static const _stepMs = 50;
  static const _moveMs = 320;

  @override
  Widget build(BuildContext context) {
    // Если в телефоне отключены анимации, показываем сразу.
    if (MediaQuery.disableAnimationsOf(context)) return child;

    // Дальше восьмого элемента задержку не увеличиваем.
    final delay = order.clamp(0, 8) * _stepMs;
    final total = delay + _moveMs;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutCubic),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
