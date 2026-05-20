// Tarjeta individual de tarea. Muestra barra de color por prioridad, título,
// descripción, badges de estado/prioridad y fecha límite (roja si vencida, ámbar si es hoy).
// Los botones de editar/eliminar aparecen al hacer hover.
import 'package:flutter/material.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';

const _months = [
  'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
  'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic',
];

String _fmtDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

class TaskCard extends StatefulWidget {
  final Task task;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool _hovered = false;

  Color get _priorityBarColor {
    switch (widget.task.priority) {
      case 'high':   return AppColors.danger;
      case 'medium': return AppColors.warning;
      default:       return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDone = widget.task.status == 'done';

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _hovered
                ? AppColors.primary.withOpacity(0.35)
                : AppColors.border,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(_hovered ? 0.08 : 0.04),
              blurRadius: _hovered ? 16 : 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Opacity(
          opacity: isDone ? 0.7 : 1.0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Priority color bar
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: _priorityBarColor,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title row + hover actions
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            widget.task.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                              decoration:
                                  isDone ? TextDecoration.lineThrough : null,
                              decorationColor: AppColors.textSecondary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        AnimatedOpacity(
                          opacity: _hovered ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 150),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _iconBtn(Icons.edit_outlined,
                                  AppColors.primary, widget.onEdit),
                              const SizedBox(width: 4),
                              _iconBtn(Icons.delete_outline_rounded,
                                  AppColors.danger, widget.onDelete),
                            ],
                          ),
                        ),
                      ],
                    ),
                    // Description
                    if (widget.task.description != null &&
                        widget.task.description!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        widget.task.description!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 14),
                    // Status + priority badges
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _statusBadge(),
                        _priorityBadge(),
                      ],
                    ),
                    // Due date
                    if (widget.task.dueDateParsed != null) ...[
                      const SizedBox(height: 10),
                      _dueDateRow(),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusBadge() {
    final Color color;
    final Color bg;
    final IconData icon;
    final String label;
    switch (widget.task.status) {
      case 'in-progress':
        color = AppColors.info;
        bg    = AppColors.infoLight;
        icon  = Icons.access_time_rounded;
        label = 'En progreso';
      case 'done':
        color = AppColors.success;
        bg    = AppColors.successLight;
        icon  = Icons.check_circle_rounded;
        label = 'Completada';
      default:
        color = AppColors.neutral;
        bg    = AppColors.neutralLight;
        icon  = Icons.radio_button_unchecked_rounded;
        label = 'Pendiente';
    }
    return _badge(icon: icon, label: label, color: color, bg: bg);
  }

  Widget _priorityBadge() {
    final Color color;
    final Color bg;
    final String label;
    switch (widget.task.priority) {
      case 'high':
        color = AppColors.danger;  bg = AppColors.dangerLight;  label = 'Alta';
      case 'medium':
        color = AppColors.warning; bg = AppColors.warningLight; label = 'Media';
      default:
        color = AppColors.success; bg = AppColors.successLight; label = 'Baja';
    }
    return _badge(label: label, color: color, bg: bg);
  }

  Widget _dueDateRow() {
    final d = widget.task.dueDateParsed!;
    final Color color;
    final IconData icon;
    if (widget.task.isOverdue) {
      color = AppColors.danger;
      icon  = Icons.warning_amber_rounded;
    } else if (widget.task.isDueToday) {
      color = AppColors.warning;
      icon  = Icons.schedule_rounded;
    } else {
      color = AppColors.textSecondary;
      icon  = Icons.calendar_today_rounded;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(
          _fmtDate(d),
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _badge({
    IconData? icon,
    required String label,
    required Color color,
    required Color bg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(label,
              style: TextStyle(
                  fontSize: 12, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}
