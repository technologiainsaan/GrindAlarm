import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/priority.dart';
import '../../../models/task_model.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onToggleComplete;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggleComplete,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = task.isCompleted;
    final isOverdue = task.isOverdue;

    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: AppColors.danger.withOpacity(0.2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.danger.withOpacity(0.5)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 24),
            SizedBox(width: 8),
            Text(
              'DELETE',
              style: TextStyle(
                color: AppColors.danger,
                fontWeight: FontWeight.w700,
                fontSize: 13,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              color: isDone ? AppColors.surface.withOpacity(0.5) : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isOverdue
                    ? AppColors.danger.withOpacity(0.6)
                    : isDone
                        ? AppColors.surfaceBorder.withOpacity(0.5)
                        : AppColors.surfaceBorder,
                width: isOverdue ? 1.5 : 1.0,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Left Priority Accent Bar
                    Container(
                      width: 5,
                      color: isDone
                          ? AppColors.textMuted.withOpacity(0.3)
                          : task.priority.color,
                    ),

                    // Main Content
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top Row: Checkbox, Title & Alarm Icon
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Custom Checkbox Button
                                GestureDetector(
                                  onTap: onToggleComplete,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 24,
                                    height: 24,
                                    margin: const EdgeInsets.only(top: 1, right: 12),
                                    decoration: BoxDecoration(
                                      color: isDone
                                          ? AppColors.success
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(7),
                                      border: Border.all(
                                        color: isDone
                                            ? AppColors.success
                                            : AppColors.textSecondary.withOpacity(0.6),
                                        width: 1.8,
                                      ),
                                    ),
                                    child: isDone
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 16,
                                            color: Colors.black,
                                          )
                                        : null,
                                  ),
                                ),

                                // Task Title
                                Expanded(
                                  child: Text(
                                    task.title,
                                    style: TextStyle(
                                      color: isDone
                                          ? AppColors.textMuted
                                          : AppColors.textPrimary,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      height: 1.3,
                                      decoration: isDone
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                      decorationColor: AppColors.textMuted,
                                    ),
                                  ),
                                ),

                                // Alarm & Friend Alert Badge
                                if (task.notifyFriendOnMiss) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: isDone
                                          ? AppColors.surfaceElevated
                                          : AppColors.accentAlert.withOpacity(0.12),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.notifications_active_rounded,
                                      size: 16,
                                      color: isDone
                                          ? AppColors.textMuted
                                          : AppColors.accentAlert,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Bottom Metadata Row: Category, Deadline & Remaining Time
                            Row(
                              children: [
                                const SizedBox(width: 36), // Aligns with title text

                                // Category Chip
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceElevated,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: AppColors.surfaceBorder,
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Text(
                                    task.category,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),

                                // Deadline Badge
                                Expanded(
                                  child: Row(
                                    children: [
                                      Icon(
                                        isOverdue
                                            ? Icons.warning_amber_rounded
                                            : Icons.access_time_rounded,
                                        size: 13,
                                        color: isDone
                                            ? AppColors.textMuted
                                            : isOverdue
                                                ? AppColors.danger
                                                : AppColors.accentCyan,
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          isDone
                                              ? task.formattedDeadline
                                              : '${task.formattedDeadline} (${task.relativeRemaining})',
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: isDone
                                                ? AppColors.textMuted
                                                : isOverdue
                                                    ? AppColors.danger
                                                    : AppColors.textSecondary,
                                            fontSize: 12,
                                            fontWeight: isOverdue
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
