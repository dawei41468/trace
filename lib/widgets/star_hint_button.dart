import 'package:flutter/material.dart';

class StarHintButton extends StatelessWidget {
  const StarHintButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.help_outline_rounded, size: 20),
      tooltip: 'Star ratings',
      onPressed: () {
        showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Star ratings'),
            content: const Text(
              '★★★ — Perfect path, no undo or backtrack\n'
              '★★ — Up to 4 undos or backtracks\n'
              '★ — Level completed',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Got it'),
              ),
            ],
          ),
        );
      },
    );
  }
}