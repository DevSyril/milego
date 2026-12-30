import 'package:budget_engine/budget_engine.dart';
import 'package:material_ui/material_ui.dart';

import 'dates.dart';

/// Asks whether the phone has the right date, before it closes many months.
Future<bool> confirmDate(
  BuildContext context,
  Day today, {
  required String reason,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: Text('Nous sommes bien le ${formatDate(today, today: _never)} ?'),
      content: Text(
        '$reason Si la date de ton téléphone est fausse, corrige-la avant de '
        "continuer : les mois passés se clôturent d'après elle.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Non'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Oui'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Forces the year to be written.
final _never = Day(1, 1, 1);
