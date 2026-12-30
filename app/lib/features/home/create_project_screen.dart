import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bottom_action.dart';
import '../../core/saving.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../setup/project_fields.dart';
import '../setup/setup_plan.dart';

class CreateProjectScreen extends ConsumerStatefulWidget {
  const CreateProjectScreen({super.key});

  @override
  ConsumerState<CreateProjectScreen> createState() =>
      _CreateProjectScreenState();
}

class _CreateProjectScreenState extends ConsumerState<CreateProjectScreen> {
  var _draft = const ProjectDraft();
  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final saved = await trySaving(
        context,
        () => ref
            .read(repositoryProvider)
            .saveProject(
              _draft.build(
                today: ref.read(todayProvider),
                newId: ref.read(newIdProvider),
              ),
            ),
      );
      if (!mounted) return;
      if (saved) {
        Navigator.pop(context);
      } else {
        setState(() => _saving = false);
      }
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Nouveau projet')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: ProjectFields(
        draft: _draft,
        onChanged: (v) => setState(() => _draft = v),
      ),
    ),
    bottomNavigationBar: BottomAction(
      label: 'Créer le projet',
      onPressed: _draft.isComplete && !_saving ? _save : null,
    ),
  );
}
