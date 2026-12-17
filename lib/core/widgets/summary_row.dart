import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class SummaryRow extends StatelessWidget {
  const SummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final style = emphasize
        ? const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)
        : const TextStyle(color: AppColors.muted);
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(
          value,
          style: emphasize
              ? style
              : const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
