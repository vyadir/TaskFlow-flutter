// Pantalla principal (dashboard). Compone el header, sección de stats, barra de filtros
// y la cuadrícula/lista de tareas. El ToastOverlay se apila en un Stack sobre el scroll.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_card.dart';
import '../widgets/task_card.dart';
import '../widgets/task_modal.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/filter_bar.dart';
import '../widgets/toast_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              _Header(),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
              _StatsSection(),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              _FiltersSection(),
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
              _TasksSection(),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
          const ToastOverlay(),
        ],
      ),
    );
  }
}

// ──────────────────────── Header ────────────────────────

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                children: [
                  // Logo
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'TaskFlow',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: () => TaskModal.show(context),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Nueva tarea'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ──────────────────────── Stats ────────────────────────

class _StatsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.watch<TaskProvider>();
    return SliverToBoxAdapter(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: LayoutBuilder(builder: (_, constraints) {
              final cols = constraints.maxWidth > 700 ? 4 : 2;
              return _grid(cols, [
                StatCard(
                  label: 'Total',
                  count: p.totalCount,
                  icon: Icons.assignment_outlined,
                  iconColor: AppColors.primary,
                  iconBg: AppColors.primaryLight,
                ),
                StatCard(
                  label: 'Pendientes',
                  count: p.todoCount,
                  icon: Icons.radio_button_unchecked_rounded,
                  iconColor: AppColors.neutral,
                  iconBg: AppColors.neutralLight,
                ),
                StatCard(
                  label: 'En progreso',
                  count: p.inProgressCount,
                  icon: Icons.access_time_rounded,
                  iconColor: AppColors.info,
                  iconBg: AppColors.infoLight,
                ),
                StatCard(
                  label: 'Completadas',
                  count: p.doneCount,
                  icon: Icons.check_circle_outline_rounded,
                  iconColor: AppColors.success,
                  iconBg: AppColors.successLight,
                ),
              ]);
            }),
          ),
        ),
      ),
    );
  }

  Widget _grid(int cols, List<Widget> children) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += cols) {
      final rowChildren = children.sublist(i, (i + cols).clamp(0, children.length));
      rows.add(Row(
        children: rowChildren
            .map((c) => Expanded(child: c))
            .expand((c) => [c, if (rowChildren.last != c) const SizedBox(width: 16)])
            .toList(),
      ));
      if (i + cols < children.length) rows.add(const SizedBox(height: 16));
    }
    return Column(children: rows);
  }
}

// ──────────────────────── Filters ────────────────────────

class _FiltersSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: FilterBar(),
          ),
        ),
      ),
    );
  }
}

// ──────────────────────── Tasks ────────────────────────

class _TasksSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.watch<TaskProvider>();

    if (p.loading) {
      return const SliverFillRemaining(
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (p.error != null) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 48, color: AppColors.textSecondary),
              const SizedBox(height: 16),
              Text('Error: ${p.error}',
                  style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: p.loadTasks,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (p.tasks.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.assignment_outlined,
                    size: 36, color: AppColors.primary),
              ),
              const SizedBox(height: 20),
              Text(
                p.hasFilters ? 'Sin resultados' : 'No hay tareas',
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                p.hasFilters
                    ? 'Prueba con otros filtros'
                    : 'Crea tu primera tarea para empezar',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              if (!p.hasFilters) ...[
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => TaskModal.show(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Nueva tarea'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return SliverToBoxAdapter(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: p.view == 'grid' ? _GridView(p) : _ListView(p),
          ),
        ),
      ),
    );
  }
}

class _GridView extends StatelessWidget {
  final TaskProvider p;
  // ignore: use_key_in_widget_constructors
  _GridView(this.p);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, constraints) {
      int cols = 1;
      if (constraints.maxWidth > 900) cols = 3;
      else if (constraints.maxWidth > 600) cols = 2;
      return _buildGrid(ctx, cols);
    });
  }

  Widget _buildGrid(BuildContext context, int cols) {
    final tasks = p.tasks;
    final rows = <Widget>[];

    for (int i = 0; i < tasks.length; i += cols) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 16));
      final rowChildren = <Widget>[];
      for (int j = 0; j < cols; j++) {
        if (rowChildren.isNotEmpty) rowChildren.add(const SizedBox(width: 16));
        final idx = i + j;
        if (idx < tasks.length) {
          final t = tasks[idx];
          rowChildren.add(Expanded(
            child: TaskCard(
              task: t,
              onEdit:   () => TaskModal.show(context, editTask: t),
              onDelete: () => ConfirmDialog.show(context, t),
            ),
          ));
        } else {
          rowChildren.add(const Expanded(child: SizedBox()));
        }
      }
      rows.add(Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: rowChildren,
      ));
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows);
  }
}

class _ListView extends StatelessWidget {
  final TaskProvider p;
  // ignore: use_key_in_widget_constructors
  _ListView(this.p);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: p.tasks
          .map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TaskCard(
                  task: t,
                  onEdit: () => TaskModal.show(context, editTask: t),
                  onDelete: () => ConfirmDialog.show(context, t),
                ),
              ))
          .toList(),
    );
  }
}
