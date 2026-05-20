// Barra de filtros del dashboard: campo de búsqueda de texto, dropdowns de estado
// y prioridad, botón "Limpiar" (condicional) y toggle de vista grid/lista.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';

class FilterBar extends StatefulWidget {
  const FilterBar({super.key});

  @override
  State<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<FilterBar> {
  late TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl =
        TextEditingController(text: context.read<TaskProvider>().search);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();

    return Row(
      children: [
        // Filters (wrappable on small screens)
        Expanded(
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Search
              SizedBox(
                width: 260,
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: provider.setSearch,
                  decoration: InputDecoration(
                    hintText: 'Buscar tareas…',
                    prefixIcon: const Icon(Icons.search_rounded,
                        size: 18, color: AppColors.textSecondary),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide:
                          const BorderSide(color: AppColors.primary, width: 2),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                  style: const TextStyle(fontSize: 14),
                ),
              ),
              // Status filter
              _FilterDropdown(
                hint: 'Estado',
                value: provider.statusFilter.isEmpty ? null : provider.statusFilter,
                items: const [
                  DropdownMenuItem(value: 'todo', child: Text('Pendiente')),
                  DropdownMenuItem(value: 'in-progress', child: Text('En progreso')),
                  DropdownMenuItem(value: 'done', child: Text('Completada')),
                ],
                onChanged: (v) => provider.setStatusFilter(v ?? ''),
              ),
              // Priority filter
              _FilterDropdown(
                hint: 'Prioridad',
                value: provider.priorityFilter.isEmpty ? null : provider.priorityFilter,
                items: const [
                  DropdownMenuItem(value: 'low', child: Text('Baja')),
                  DropdownMenuItem(value: 'medium', child: Text('Media')),
                  DropdownMenuItem(value: 'high', child: Text('Alta')),
                ],
                onChanged: (v) => provider.setPriorityFilter(v ?? ''),
              ),
              // Clear filters
              if (provider.hasFilters)
                TextButton.icon(
                  onPressed: () {
                    _searchCtrl.clear();
                    provider.clearFilters();
                  },
                  icon: const Icon(Icons.close_rounded, size: 16),
                  label: const Text('Limpiar'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // View toggle — siempre a la derecha
        _ViewToggle(),
      ],
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  final String hint;
  final String? value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;

  const _FilterDropdown({
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(hint,
              style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          items: items,
          onChanged: onChanged,
          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              color: AppColors.textSecondary, size: 20),
          isDense: true,
        ),
      ),
    );
  }
}

class _ViewToggle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final isGrid = provider.view == 'grid';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToggleBtn(
            icon: Icons.grid_view_rounded,
            active: isGrid,
            onTap: () { if (!isGrid) provider.toggleView(); },
          ),
          _ToggleBtn(
            icon: Icons.view_list_rounded,
            active: !isGrid,
            onTap: () { if (isGrid) provider.toggleView(); },
          ),
        ],
      ),
    );
  }
}

class _ToggleBtn extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _ToggleBtn({required this.icon, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: active ? AppColors.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon,
            size: 18,
            color: active ? AppColors.primary : AppColors.textSecondary),
      ),
    );
  }
}
