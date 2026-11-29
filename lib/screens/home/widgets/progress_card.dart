import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class ProgressCard extends StatelessWidget {
  final int completed;
  final int total;
  final int overdue;
  final double progress;

  const ProgressCard({
    super.key,
    required this.completed,
    required this.total,
    required this.overdue,
    required this.progress,
  });

  String _getMotivationalBadge(double prog, int tot) {
    if (tot == 0) return 'NO MISSIONS TODAY';
    if (prog >= 1.0) return 'UNSTOPPABLE 🏆';
    if (prog >= 0.75) return 'CRUSHING IT ⚡';
    if (prog >= 0.50) return 'HALFWAY THERE 💪';
    if (prog > 0.0) return 'LOCKED IN 🎯';
    return 'TIME TO GRIND 🔥';
  }

  @override
  Widget build(BuildContext context) {
    final percentage = (progress * 100).round();
    final badge = _getMotivationalBadge(progress, total);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Label & Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "TODAY'S GRIND",
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.4),
                    width: 1,
                  ),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    color: AppColors.primaryLight,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Percentage & Fraction
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$percentage%',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.0,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$completed of $total completed',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Custom Gradient Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 10,
              width: double.infinity,
              color: AppColors.surfaceElevated,
              child: Stack(
                children: [
                  AnimatedFractionallySizedBox(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    widthFactor: total == 0 ? 0.0 : progress.clamp(0.0, 1.0),
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: AppColors.progressGradient,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Stats chips row
          Row(
            children: [
              _buildStatChip(
                label: 'Completed',
                count: completed,
                color: AppColors.success,
                icon: Icons.check_circle_outline_rounded,
              ),
              const SizedBox(width: 8),
              _buildStatChip(
                label: 'Pending',
                count: total - completed > 0 ? total - completed : 0,
                color: AppColors.accentCyan,
                icon: Icons.schedule_rounded,
              ),
              if (overdue > 0) ...[
                const SizedBox(width: 8),
                _buildStatChip(
                  label: 'Overdue',
                  count: overdue,
                  color: AppColors.danger,
                  icon: Icons.error_outline_rounded,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required String label,
    required int count,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.25), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            '$count $label',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
