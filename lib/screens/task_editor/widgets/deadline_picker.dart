import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_time_utils.dart';

class DeadlinePicker extends StatelessWidget {
  final DateTime selectedDeadline;
  final ValueChanged<DateTime> onDeadlineChanged;

  const DeadlinePicker({
    super.key,
    required this.selectedDeadline,
    required this.onDeadlineChanged,
  });

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDeadline,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
            dialogBackgroundColor: AppColors.surface,
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      onDeadlineChanged(
        DateTime(
          picked.year,
          picked.month,
          picked.day,
          selectedDeadline.hour,
          selectedDeadline.minute,
        ),
      );
    }
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(selectedDeadline),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      onDeadlineChanged(
        DateTime(
          selectedDeadline.year,
          selectedDeadline.month,
          selectedDeadline.day,
          picked.hour,
          picked.minute,
        ),
      );
    }
  }

  void _applyPreset(Duration offset, {int? setHour, int? setMinute}) {
    final now = DateTime.now();
    DateTime target;
    if (setHour != null && setMinute != null) {
      target = DateTime(now.year, now.month, now.day, setHour, setMinute)
          .add(offset);
    } else {
      target = now.add(offset);
    }
    onDeadlineChanged(target);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'DEADLINE & TIME',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 10),

        // Quick Preset Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              _buildPresetChip(
                label: '+1 Hour',
                onTap: () => _applyPreset(const Duration(hours: 1)),
              ),
              const SizedBox(width: 8),
              _buildPresetChip(
                label: '+3 Hours',
                onTap: () => _applyPreset(const Duration(hours: 3)),
              ),
              const SizedBox(width: 8),
              _buildPresetChip(
                label: 'Tonight 11:59 PM',
                onTap: () => _applyPreset(
                  Duration.zero,
                  setHour: 23,
                  setMinute: 59,
                ),
              ),
              const SizedBox(width: 8),
              _buildPresetChip(
                label: 'Tomorrow 9:00 AM',
                onTap: () => _applyPreset(
                  const Duration(days: 1),
                  setHour: 9,
                  setMinute: 0,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Date & Time Selectors Row
        Row(
          children: [
            // Date Card
            Expanded(
              flex: 3,
              child: InkWell(
                onTap: () => _pickDate(context),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.surfaceBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        size: 16,
                        color: AppColors.accentCyan,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          DateTimeUtils.isToday(selectedDeadline)
                              ? 'Today'
                              : DateFormat('EEE, MMM d').format(selectedDeadline),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),

            // Time Card
            Expanded(
              flex: 2,
              child: InkWell(
                onTap: () => _pickTime(context),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.surfaceBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.access_time_filled_rounded,
                        size: 16,
                        color: AppColors.primaryLight,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          DateTimeUtils.formatTime(selectedDeadline),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPresetChip({
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
