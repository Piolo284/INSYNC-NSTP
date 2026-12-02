import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// How close a to-do activity is to its deadline. Drives the colored
/// highlight on the dashboard's Pending Activities so trainees are warned
/// before (and after) a due date passes.
enum DueUrgency { overdue, today, soon, later, none }

/// Days ahead that still count as "due soon".
const int kDueSoonDays = 3;

DueUrgency dueUrgencyOf(Map<String, dynamic> task) {
  if ((task['status'] ?? '').toString() == 'Missing') return DueUrgency.overdue;
  final deadline = DateTime.tryParse((task['deadline'] ?? '').toString())?.toLocal();
  if (deadline == null) return DueUrgency.none;

  final now = DateTime.now();
  if (deadline.isBefore(now)) return DueUrgency.overdue;
  final days = _daysBetween(now, deadline);
  if (days == 0) return DueUrgency.today;
  if (days <= kDueSoonDays) return DueUrgency.soon;
  return DueUrgency.later;
}

int _daysBetween(DateTime from, DateTime to) {
  final a = DateTime(from.year, from.month, from.day);
  final b = DateTime(to.year, to.month, to.day);
  return b.difference(a).inDays;
}

/// Short label such as "Overdue", "Due today", "Due tomorrow", "Due in 3 days".
String dueLabelOf(Map<String, dynamic> task) {
  final urgency = dueUrgencyOf(task);
  final deadline = DateTime.tryParse((task['deadline'] ?? '').toString())?.toLocal();
  switch (urgency) {
    case DueUrgency.overdue:
      return 'Overdue';
    case DueUrgency.today:
      return 'Due today';
    case DueUrgency.soon:
      final days = _daysBetween(DateTime.now(), deadline!);
      return days == 1 ? 'Due tomorrow' : 'Due in $days days';
    case DueUrgency.later:
      return 'Upcoming';
    case DueUrgency.none:
      return 'No deadline';
  }
}

Color dueColorOf(DueUrgency urgency) {
  switch (urgency) {
    case DueUrgency.overdue:
    case DueUrgency.today:
      return AppColors.error;
    case DueUrgency.soon:
      return AppColors.orange;
    case DueUrgency.later:
    case DueUrgency.none:
      return AppColors.textSecondary;
  }
}

bool isDueUrgent(DueUrgency u) =>
    u == DueUrgency.overdue || u == DueUrgency.today || u == DueUrgency.soon;

/// Colored pill shown next to a to-do's due date when it needs attention.
class DueDateChip extends StatelessWidget {
  const DueDateChip(this.task, {super.key});

  final Map<String, dynamic> task;

  @override
  Widget build(BuildContext context) {
    final urgency = dueUrgencyOf(task);
    if (!isDueUrgent(urgency)) return const SizedBox.shrink();
    final color = dueColorOf(urgency);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            urgency == DueUrgency.overdue
                ? Icons.error_outline
                : Icons.schedule,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 3),
          Text(
            dueLabelOf(task),
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Warning card at the top of the dashboard summarising to-do activities
/// that are overdue or due within [kDueSoonDays] days. Renders nothing when
/// there is nothing urgent.
class DueDateWarningBanner extends StatelessWidget {
  const DueDateWarningBanner({super.key, required this.tasks, this.onTap});

  final List<Map<String, dynamic>> tasks;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    var overdue = 0;
    var dueToday = 0;
    var dueSoon = 0;
    for (final t in tasks) {
      switch (dueUrgencyOf(t)) {
        case DueUrgency.overdue:
          overdue++;
        case DueUrgency.today:
          dueToday++;
        case DueUrgency.soon:
          dueSoon++;
        default:
          break;
      }
    }
    if (overdue + dueToday + dueSoon == 0) return const SizedBox.shrink();

    final critical = overdue > 0 || dueToday > 0;
    final color = critical ? AppColors.error : AppColors.orange;
    final parts = [
      if (overdue > 0) '$overdue overdue',
      if (dueToday > 0) '$dueToday due today',
      if (dueSoon > 0) '$dueSoon due within $kDueSoonDays days',
    ];
    final total = overdue + dueToday + dueSoon;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppColors.radiusSm),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppColors.radiusSm),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppColors.radiusSm),
              border: Border.all(color: color.withValues(alpha: 0.45)),
            ),
            child: Row(
              children: [
                Icon(Icons.alarm, color: color, size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        total == 1
                            ? 'You have 1 activity that needs attention'
                            : 'You have $total activities that need attention',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${parts.join(' • ')}. Submit before the due date.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onTap != null)
                  Icon(Icons.chevron_right, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
