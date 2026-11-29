import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/priority.dart';
import '../../../providers/task_provider.dart';

class PrioritySortBar extends StatelessWidget {
  final Priority? selectedPriority;
  final PrioritySort currentSort;
  final ValueChanged<Priority?> onPrioritySelected;
  final ValueChanged<PrioritySort> onSortChanged;

  const PrioritySortBar({
    super.key,
    required this.selectedPriority,
    required this.currentSort,
    required this.onPrioritySelected,
    required this.onSortChanged,
  });

  void _showSortMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Sort Tasks By',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              _buildSortOption(
                ctx,
                title: 'Earliest Deadline First',
                icon: Icons.timer_outlined,
                sort: PrioritySort.deadlineEarliest,
              ),
              _buildSortOption(
                ctx,
                title: 'Priority: High to Low',
                icon: Icons.arrow_upward_rounded,
                sort: PrioritySort.highToLow,
              ),
              _buildSortOption(
                ctx,
                title: 'Priority: Low to High',
                icon: Icons.arrow_downward_rounded,
                sort: PrioritySort.lowToHigh,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortOption(
    BuildContext context, {
    required String title,
    required IconData icon,
    required PrioritySort sort,
  }) {
    final isSelected = currentSort == sort;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: isSelected ? AppColors.accentCyan : AppColors.textSecondary,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? AppColors.accentCyan : AppColors.textPrimary,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          fontSize: 15,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_rounded, color: AppColors.accentCyan)
          : null,
      onTap: () {
        onSortChanged(sort);
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // Priority Filters (All, High, Medium, Low)
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildPriorityChip(
                    label: 'All',
                    isSelected: selectedPriority == null,
                    color: AppColors.textSecondary,
                    onTap: () => onPrioritySelected(null),
                  ),
                  const SizedBox(width: 6),
                  _buildPriorityChip(
                    label: 'High',
                    isSelected: selectedPriority == Priority.high,
                    color: AppColors.priorityHigh,
                    onTap: () => onPrioritySelected(
                      selectedPriority == Priority.high ? null : Priority.high,
                    ),
                  ),
                  const SizedBox(width: 6),
                  _buildPriorityChip(
                    label: 'Med',
                    isSelected: selectedPriority == Priority.medium,
                    color: AppColors.priorityMedium,
                    onTap: () => onPrioritySelected(
                      selectedPriority == Priority.medium ? null : Priority.medium,
                    ),
                  ),
                  const SizedBox(width: 6),
                  _buildPriorityChip(
                    label: 'Low',
                    isSelected: selectedPriority == Priority.low,
                    color: AppColors.priorityLow,
                    onTap: () => onPrioritySelected(
                      selectedPriority == Priority.low ? null : Priority.low,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Sort Button
          InkWell(
            onTap: () => _showSortMenu(context),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.surfaceBorder),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.sort_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Sort',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityChip({
    required String label,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.18) : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : AppColors.surfaceBorder,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? color : AppColors.textSecondary,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
