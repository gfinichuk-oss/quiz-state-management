import 'package:flutter/material.dart';

/// Вигляд варіанта відповіді.
enum OptionStatus {
  /// Звичайний, нічого не вибрано.
  idle,

  /// Підсвічений вибір, ще не підтверджений кнопкою.
  selected,

  /// Правильна відповідь (після підтвердження).
  correct,

  /// Неправильна відповідь, яку обрав користувач (після підтвердження).
  wrong,

  /// Решта варіантів після підтвердження.
  dimmed,
}

/// Один варіант відповіді. Не має власного стану: вигляд задається ззовні.
class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.label,
    required this.status,
    this.onTap,
  });

  final String label;
  final OptionStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color background, Color border, IconData icon, Color iconColor) =
        switch (status) {
      OptionStatus.idle => (
          scheme.surface,
          scheme.outlineVariant,
          Icons.radio_button_unchecked,
          scheme.outline,
        ),
      OptionStatus.selected => (
          scheme.secondaryContainer,
          scheme.primary,
          Icons.radio_button_checked,
          scheme.primary,
        ),
      OptionStatus.correct => (
          scheme.primaryContainer,
          scheme.primary,
          Icons.check_circle,
          scheme.primary,
        ),
      OptionStatus.wrong => (
          scheme.errorContainer,
          scheme.error,
          Icons.cancel,
          scheme.error,
        ),
      OptionStatus.dimmed => (
          scheme.surface,
          scheme.outlineVariant,
          Icons.radio_button_unchecked,
          scheme.outlineVariant,
        ),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: background,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: border, width: 1.5),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(icon, color: iconColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
