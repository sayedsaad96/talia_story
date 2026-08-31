import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/localization/app_localizations.dart';

/// FR-11 parent gate: a simple confirmation in front of settings/purchase/
/// account actions so a young child can't casually trigger them.
Future<bool> showParentGate(BuildContext context) async {
  final random = Random();
  final a = random.nextInt(6) + 3;
  final b = random.nextInt(6) + 2;
  final controller = TextEditingController();
  final l10n = AppLocalizations.of(context);
  var wrongAttempt = false;

  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(l10n.parentGateTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.parentGateBody),
                const SizedBox(height: 12),
                Text('$a + $b = ?', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                ),
                if (wrongAttempt) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.parentGateWrong,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.parentGateCancel),
              ),
              FilledButton(
                onPressed: () {
                  if (int.tryParse(controller.text.trim()) == a + b) {
                    Navigator.of(context).pop(true);
                  } else {
                    setState(() => wrongAttempt = true);
                  }
                },
                child: Text(l10n.parentGateConfirm),
              ),
            ],
          );
        },
      );
    },
  );
  return result ?? false;
}
