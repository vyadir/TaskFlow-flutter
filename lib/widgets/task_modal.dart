// Modal de creación y edición de tareas. Reutiliza el mismo widget según si
// recibe editTask o no. Incluye animación scale+fade al abrir y cierre con Escape.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';

class TaskModal extends StatefulWidget {
  final Task? editTask;

  const TaskModal({super.key, this.editTask});

  static Future<void> show(BuildContext context, {Task? editTask}) {
    return showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => TaskModal(editTask: editTask),
    );
  }

  @override
  State<TaskModal> createState() => _TaskModalState();
}

class _TaskModalState extends State<TaskModal> with SingleTickerProviderStateMixin {
  late TaskFormData _form;
  bool _saving = false;
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _fade;
  final _titleFocus = FocusNode();

  bool get _isEdit => widget.editTask != null;

  @override
  void initState() {
    super.initState();
    _form = widget.editTask != null
        ? TaskFormData.fromTask(widget.editTask!)
        : const TaskFormData();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack)
        .drive(Tween(begin: 0.92, end: 1.0));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut)
        .drive(Tween(begin: 0.0, end: 1.0));
    _ctrl.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) => _titleFocus.requestFocus());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_form.title.trim().isEmpty || _saving) return;
    setState(() => _saving = true);
    final provider = context.read<TaskProvider>();
    bool ok;
    if (_isEdit) {
      ok = await provider.updateTask(widget.editTask!.id, _form);
    } else {
      ok = await provider.createTask(_form);
    }
    if (mounted && ok) Navigator.of(context).pop();
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode(),
      autofocus: true,
      onKeyEvent: (e) {
        if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.escape) {
          Navigator.of(context).pop();
        }
      },
      child: FadeTransition(
        opacity: _fade,
        child: ScaleTransition(
          scale: _scale,
          child: Dialog(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _header(),
                    const SizedBox(height: 24),
                    _field('Título', _titleInput()),
                    const SizedBox(height: 16),
                    _field('Descripción', _descInput()),
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(child: _field('Estado', _statusDropdown())),
                      const SizedBox(width: 12),
                      Expanded(child: _field('Prioridad', _priorityDropdown())),
                    ]),
                    const SizedBox(height: 16),
                    _field('Fecha límite', _dateInput()),
                    const SizedBox(height: 28),
                    _actions(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() => Row(
        children: [
          Text(
            _isEdit ? 'Editar tarea' : 'Nueva tarea',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          InkWell(
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 22),
            ),
          ),
        ],
      );

  Widget _field(String label, Widget child) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          const SizedBox(height: 6),
          child,
        ],
      );

  Widget _titleInput() => TextFormField(
        focusNode: _titleFocus,
        initialValue: _form.title,
        onChanged: (v) => _form = _form.copyWith(title: v),
        decoration: const InputDecoration(hintText: 'Título de la tarea'),
        style: const TextStyle(fontSize: 14),
      );

  Widget _descInput() => TextFormField(
        initialValue: _form.description,
        onChanged: (v) => _form = _form.copyWith(description: v),
        maxLines: 3,
        decoration: const InputDecoration(hintText: 'Descripción (opcional)'),
        style: const TextStyle(fontSize: 14),
      );

  Widget _statusDropdown() => _dropdown(
        value: _form.status,
        items: const [
          DropdownMenuItem(value: 'todo', child: Text('Pendiente')),
          DropdownMenuItem(value: 'in-progress', child: Text('En progreso')),
          DropdownMenuItem(value: 'done', child: Text('Completada')),
        ],
        onChanged: (v) => setState(() => _form = _form.copyWith(status: v!)),
      );

  Widget _priorityDropdown() => _dropdown(
        value: _form.priority,
        items: const [
          DropdownMenuItem(value: 'low', child: Text('Baja')),
          DropdownMenuItem(value: 'medium', child: Text('Media')),
          DropdownMenuItem(value: 'high', child: Text('Alta')),
        ],
        onChanged: (v) => setState(() => _form = _form.copyWith(priority: v!)),
      );

  Widget _dropdown<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) =>
      DropdownButtonFormField<T>(
        value: value,
        items: items,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
        decoration: InputDecoration(
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary, width: 2)),
        ),
      );

  Widget _dateInput() => TextFormField(
        initialValue: _form.dueDate,
        onChanged: (v) => _form = _form.copyWith(dueDate: v),
        decoration: const InputDecoration(hintText: 'YYYY-MM-DD'),
        style: const TextStyle(fontSize: 14),
        keyboardType: TextInputType.datetime,
      );

  Widget _actions() => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          OutlinedButton(
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: (_form.title.trim().isEmpty || _saving) ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Text(_isEdit ? 'Guardar cambios' : 'Crear tarea'),
          ),
        ],
      );
}
