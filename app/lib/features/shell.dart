import 'package:material_ui/material_ui.dart';

import 'entry/entry_screen.dart';
import 'home/home_screen.dart';

/// The tabs, with the expense button always at hand.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  @override
  Widget build(BuildContext context) => Scaffold(
    body: const HomeScreen(),
    floatingActionButton: FloatingActionButton(
      tooltip: 'Nouvelle dépense',
      onPressed: () => enterExpense(context),
      child: const Icon(Icons.add),
    ),
  );
}
