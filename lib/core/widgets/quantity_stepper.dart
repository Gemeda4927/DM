import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 99,
    this.compact = false,
  });

  final int value;
  final int min;
  final int max;
  final bool compact;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 30.0 : 40.0;
    Widget btn(IconData icon, VoidCallback? onTap) => SizedBox(
      width: size,
      height: size,
      child: IconButton(
        padding: EdgeInsets.zero,
        iconSize: compact ? 16 : 20,
        onPressed: onTap,
        icon: Icon(icon),
        color: AppColors.ink,
        disabledColor: AppColors.muted.withValues(alpha: 0.4),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(compact ? 10 : 14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(Icons.remove, value > min ? () => onChanged(value - 1) : null),
          SizedBox(
            width: compact ? 22 : 30,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: compact ? 13 : 16,
              ),
            ),
          ),
          btn(Icons.add, value < max ? () => onChanged(value + 1) : null),
        ],
      ),
    );
  }
}
