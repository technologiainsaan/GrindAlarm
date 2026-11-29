import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_time_utils.dart';
import '../../models/parsed_routine_task.dart';
import '../../models/priority.dart';
import '../../providers/task_provider.dart';
import '../../widgets/custom_button.dart';

class RoutinePreviewScreen extends StatefulWidget {
  final List<ParsedRoutineTask> extractedTasks;
  final String sourceDescription; // e.g., "Physics Syllabus.pdf" or "Photo Routine"

  const RoutinePreviewScreen({
    super.key,
    required this.extractedTasks,
    required this.sourceDescription,
  });

  @override
  State<RoutinePreviewScreen> createState() => _RoutinePreviewScreenState();
}

class _RoutinePreviewScreenState extends State<RoutinePreviewScreen> {
  late List<ParsedRoutineTask> _tasks;
  bool _enableLoudAlarms = true;
  bool _isImporting = false;

  @override
  void initState() {
    super.initState();
    _tasks = widget.extractedTasks;
  }

  int get _selectedCount => _tasks.where((t) => t.isSelected).length;

  void _toggleSelectAll() {
    final allSelected = _selectedCount == _tasks.length;
    setState(() {
      for (var task in _tasks) {
        task.isSelected = !allSelected;
      }
    });
  }

  Future<void> _editTaskTitle(int index) async {
    final task = _tasks[index];
    final controller = TextEditingController(text: task.title);

    final newTitle = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Edit Mission Title',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary),
          cursorColor: AppColors.primaryLight,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surfaceElevated,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.surfaceBorder),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (newTitle != null && newTitle.isNotEmpty) {
      setState(() {
        task.title = newTitle;
      });
    }
  }

  void _cyclePriority(int index) {
    setState(() {
      final current = _tasks[index].priority;
      if (current == Priority.high) {
        _tasks[index].priority = Priority.medium;
      } else if (current == Priority.medium) {
        _tasks[index].priority = Priority.low;
      } else {
        _tasks[index].priority = Priority.high;
      }
    });
  }

  Future<void> _importTasks() async {
    final selected = _tasks.where((t) => t.isSelected).toList();
    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one mission to import.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() => _isImporting = true);

    final provider = context.read<TaskProvider>();

    try {
      for (final routineTask in selected) {
        await provider.addTask(
          title: routineTask.title,
          category: routineTask.category,
          priority: routineTask.priority,
          deadlineTime: routineTask.deadlineTime,
          notifyFriendOnMiss: _enableLoudAlarms,
        );
      }

      if (mounted) {
        Navigator.of(context).pop(); // Back to Home
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Locked in ${selected.length} missions with ${_enableLoudAlarms ? 'loud alarms' : 'alarms off'}!',
            ),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error importing tasks: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isImporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final allSelected = _selectedCount == _tasks.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Extracted Routine Review'),
        actions: [
          TextButton(
            onPressed: _toggleSelectAll,
            child: Text(
              allSelected ? 'Deselect All' : 'Select All',
              style: const TextStyle(
                color: AppColors.accentCyan,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Subtitle banner with source name
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              color: AppColors.surface,
              child: Row(
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.accentCyan,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Gemini extracted ${_tasks.length} missions from ${widget.sourceDescription}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            // Extracted Tasks List
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                itemCount: _tasks.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final task = _tasks[index];
                  final prioColor = task.priority.color;

                  return Container(
                    decoration: BoxDecoration(
                      color: task.isSelected
                          ? AppColors.surface
                          : AppColors.surface.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: task.isSelected
                            ? AppColors.surfaceBorder
                            : AppColors.surfaceBorder.withOpacity(0.4),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Left Accent Stripe
                            Container(
                              width: 5,
                              color: task.isSelected ? prioColor : AppColors.textMuted,
                            ),

                            // Main Card Content
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Checkbox
                                    Checkbox(
                                      value: task.isSelected,
                                      activeColor: AppColors.primary,
                                      checkColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      onChanged: (val) {
                                        setState(() {
                                          task.isSelected = val ?? false;
                                        });
                                      },
                                    ),

                                    // Details
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          InkWell(
                                            onTap: () => _editTaskTitle(index),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    task.title,
                                                    style: TextStyle(
                                                      color: task.isSelected
                                                          ? AppColors.textPrimary
                                                          : AppColors.textMuted,
                                                      fontSize: 15,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                                const Icon(
                                                  Icons.edit_outlined,
                                                  size: 15,
                                                  color: AppColors.textMuted,
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              // Category
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 3,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.surfaceElevated,
                                                  borderRadius:
                                                      BorderRadius.circular(6),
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

                                              // Clickable Priority Badge
                                              InkWell(
                                                onTap: () => _cyclePriority(index),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: prioColor
                                                        .withOpacity(0.15),
                                                    borderRadius:
                                                        BorderRadius.circular(6),
                                                    border: Border.all(
                                                      color: prioColor
                                                          .withOpacity(0.3),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    '${task.priority.displayName} Prio',
                                                    style: TextStyle(
                                                      color: prioColor,
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),

                                              // Deadline Time
                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons.schedule_rounded,
                                                    size: 13,
                                                    color: AppColors.accentCyan,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    DateTimeUtils.formatDeadline(
                                                        task.deadlineTime),
                                                    style: const TextStyle(
                                                      color: AppColors.textSecondary,
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Bottom Actions Container
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  top: BorderSide(color: AppColors.surfaceBorder),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Loud Alarm Toggle for all imported tasks
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.crisis_alert_rounded,
                            size: 18,
                            color: AppColors.accentAlert,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Enable Loud Alarm for all',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Switch.adaptive(
                        value: _enableLoudAlarms,
                        activeColor: AppColors.accentAlert,
                        onChanged: (val) => setState(() => _enableLoudAlarms = val),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      text: 'Import $_selectedCount Missions & Set Alarms',
                      icon: Icons.check_circle_rounded,
                      isLoading: _isImporting,
                      onPressed: _importTasks,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
