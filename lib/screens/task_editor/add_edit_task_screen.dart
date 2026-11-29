import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/priority.dart';
import '../../models/task_model.dart';
import '../../providers/task_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import 'widgets/accountability_toggle.dart';
import 'widgets/category_selector.dart';
import 'widgets/deadline_picker.dart';
import 'widgets/priority_selector.dart';

class AddEditTaskScreen extends StatefulWidget {
  final TaskModel? taskToEdit;

  const AddEditTaskScreen({
    super.key,
    this.taskToEdit,
  });

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late String _selectedCategory;
  late Priority _selectedPriority;
  late DateTime _selectedDeadline;
  late bool _notifyFriendOnMiss;
  bool _isSaving = false;

  bool get isEditing => widget.taskToEdit != null;

  @override
  void initState() {
    super.initState();
    final task = widget.taskToEdit;
    _titleController = TextEditingController(text: task?.title ?? '');
    _selectedCategory = task?.category ?? AppStrings.categoryGrindWork;
    _selectedPriority = task?.priority ?? Priority.high;

    // Default deadline: today at 11:59 PM if new task
    final now = DateTime.now();
    _selectedDeadline = task?.deadlineTime ??
        DateTime(now.year, now.month, now.day, 23, 59);

    _notifyFriendOnMiss = task?.notifyFriendOnMiss ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final provider = context.read<TaskProvider>();

    try {
      if (isEditing) {
        final updated = widget.taskToEdit!.copyWith(
          title: _titleController.text.trim(),
          category: _selectedCategory,
          priority: _selectedPriority,
          deadlineTime: _selectedDeadline,
          notifyFriendOnMiss: _notifyFriendOnMiss,
        );
        await provider.updateTask(updated);
      } else {
        await provider.addTask(
          title: _titleController.text.trim(),
          category: _selectedCategory,
          priority: _selectedPriority,
          deadlineTime: _selectedDeadline,
          notifyFriendOnMiss: _notifyFriendOnMiss,
        );
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing ? 'Grind mission updated.' : 'New grind locked in!',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save grind: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _deleteTask() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Delete Grind Mission?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: const Text(
          'Are you sure you want to discard this task? Giving up is not an option.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep It'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<TaskProvider>().deleteTask(widget.taskToEdit!.id);
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<TaskProvider>().categories;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Mission' : 'New Grind Mission'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
              tooltip: 'Delete Mission',
              onPressed: _deleteTask,
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            children: [
              // Title Field
              CustomTextField(
                controller: _titleController,
                labelText: 'MISSION TITLE',
                hintText: 'e.g., Complete LeetCode Hard, Revise OS Chapter 4',
                prefixIcon: Icons.track_changes_rounded,
                maxLines: 2,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Title is required. Name your mission.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Category Selector
              CategorySelector(
                categories: categories,
                selectedCategory: _selectedCategory,
                onSelected: (cat) => setState(() => _selectedCategory = cat),
                onAddCustomCategory: (cat) async {
                  await context.read<TaskProvider>().addCategory(cat);
                  setState(() => _selectedCategory = cat);
                },
              ),
              const SizedBox(height: 24),

              // Priority Selector
              PrioritySelector(
                selectedPriority: _selectedPriority,
                onSelected: (p) => setState(() => _selectedPriority = p),
              ),
              const SizedBox(height: 24),

              // Deadline Picker
              DeadlinePicker(
                selectedDeadline: _selectedDeadline,
                onDeadlineChanged: (dt) => setState(() => _selectedDeadline = dt),
              ),
              const SizedBox(height: 28),

              // Accountability & Loud Alarm Toggle
              AccountabilityToggle(
                isEnabled: _notifyFriendOnMiss,
                onChanged: (val) => setState(() => _notifyFriendOnMiss = val),
              ),
              const SizedBox(height: 36),

              // Submit Button
              CustomButton(
                text: isEditing ? 'Update Grind' : 'Lock In Mission',
                icon: isEditing ? Icons.save_rounded : Icons.lock_clock_rounded,
                isLoading: _isSaving,
                onPressed: _saveTask,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
