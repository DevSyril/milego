import 'package:material_ui/material_ui.dart';

import '../core/navigation.dart';
import 'afford/afford_screen.dart';
import 'entry/entry_screen.dart';
import 'envelopes/envelopes_screen.dart';
import 'history/history_screen.dart';
import 'home/home_screen.dart';
import 'project/project_screen.dart';

/// The tabs, with the expense button always at hand.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _tab == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) setState(() => _tab = 0);
    },
    child: Scaffold(
      body: switch (_tab) {
        0 => HomeScreen(onProject: () => setState(() => _tab = 2)),
        1 => const EnvelopesScreen(),
        2 => const ProjectScreen(),
        _ => const HistoryScreen(),
      },
      floatingActionButtonLocation: _tab == 0
          ? FloatingActionButtonLocation.centerFloat
          : null,
      floatingActionButton: _tab == 0
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.tonal(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(64, 56),
                        elevation: 3,
                      ),
                      onPressed: () =>
                          openScreen(context, const AffordScreen()),
                      child: const Text(
                        "Je peux me l'offrir ?",
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const _NewExpenseButton(),
                ],
              ),
            )
          : const _NewExpenseButton(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (tab) => setState(() => _tab = tab),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.mail_outline),
            selectedIcon: Icon(Icons.mail),
            label: 'Enveloppes',
          ),
          NavigationDestination(
            icon: Icon(Icons.savings_outlined),
            selectedIcon: Icon(Icons.savings),
            label: 'Projet',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Historique',
          ),
        ],
      ),
    ),
  );
}

class _NewExpenseButton extends StatelessWidget {
  const _NewExpenseButton();

  @override
  Widget build(BuildContext context) => FloatingActionButton(
    tooltip: 'Nouvelle dépense',
    onPressed: () => enterExpense(context),
    child: const Icon(Icons.add),
  );
}
