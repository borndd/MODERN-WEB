import 'package:flutter/services.dart';

/// Тонкая обёртка над HapticFeedback — выразительные имена для частых сценариев.
/// HapticFeedback на Android отрабатывает через стандартный vibrator,
/// на iOS — через нативный Taptic Engine (намного приятнее тактильно).
class Haptics {
  /// Лёгкое касание: переключение таба, выбор в списке, чекбокс.
  static void select() => HapticFeedback.selectionClick();

  /// Подтверждающий лёгкий "тук": добавлен в корзину, изменение количества.
  static void light() => HapticFeedback.lightImpact();

  /// Заметный "толчок": важное действие — оформить заказ, подтвердить удаление.
  static void medium() => HapticFeedback.mediumImpact();

  /// Жёсткий тук: ошибка, отказ, недопустимое действие.
  static void heavy() => HapticFeedback.heavyImpact();
}
