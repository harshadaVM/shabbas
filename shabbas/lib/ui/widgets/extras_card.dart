import 'package:flutter/material.dart';

class ExtrasCard extends StatelessWidget {
  final List<String> snackingOptions;
  final List<String> sweetCravingOptions;

  const ExtrasCard({
    super.key,
    required this.snackingOptions,
    required this.sweetCravingOptions,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: const Text(
            'If you feel hungry (any day)',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Snacking & munching', style: textTheme.labelLarge),
            for (final item in snackingOptions) Text('• $item'),
            const SizedBox(height: 8),
            Text('Sweet cravings', style: textTheme.labelLarge),
            for (final item in sweetCravingOptions) Text('• $item'),
          ],
        ),
      ),
    );
  }
}
