import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../theme/shabbas_colors.dart';

class GroceryListScreen extends StatefulWidget {
  final List<String> items;

  const GroceryListScreen({super.key, required this.items});

  @override
  State<GroceryListScreen> createState() => _GroceryListScreenState();
}

class _GroceryListScreenState extends State<GroceryListScreen> {
  late List<String> _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = List.of(widget.items);
  }

  void _markAvailable(String item) {
    setState(() => _remaining.remove(item));
  }

  @override
  Widget build(BuildContext context) {
    final done = _remaining.isEmpty;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset('assets/brand/feature-icons/icon-diet.svg', width: 40, height: 40),
            const SizedBox(width: 12),
            Text(done ? 'Grocery List' : 'Grocery List (${_remaining.length} left)'),
          ],
        ),
      ),
      body: done ? _buildDone(context) : _buildList(context),
    );
  }

  Widget _buildDone(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: ShabbasColors.amber, size: 64),
          const SizedBox(height: 12),
          Text(
            'Shopping Done!',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    return ListView.builder(
      itemCount: _remaining.length,
      itemBuilder: (context, index) {
        final item = _remaining[index];
        return CheckboxListTile(
          key: ValueKey(item),
          value: false,
          title: Text(item),
          onChanged: (_) => _markAvailable(item),
        );
      },
    );
  }
}
