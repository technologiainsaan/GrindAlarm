import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/task_model.dart';
import '../../providers/task_provider.dart';
import '../../services/api_key_service.dart';
import '../../services/gemini_routine_service.dart';
import '../alarm_ring/alarm_ring_screen.dart';
import '../routine_scanner/routine_preview_screen.dart';
import '../settings/settings_screen.dart';
import '../task_editor/add_edit_task_screen.dart';
import 'widgets/category_filter_bar.dart';
import 'widgets/empty_task_view.dart';
import 'widgets/priority_sort_bar.dart';
import 'widgets/progress_card.dart';
import 'widgets/task_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openAddTask(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddEditTaskScreen()),
    );
  }

  void _openEditTask(BuildContext context, TaskModel task) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddEditTaskScreen(taskToEdit: task)),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  void _showScanBottomSheet(BuildContext context) {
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
              const Row(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.accentCyan,
                    size: 22,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Scan Routine with Gemini AI',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Upload a handwritten photo or syllabus PDF to auto-extract missions.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 18),

              // Option 1: Pick Camera
              _buildScanTile(
                ctx,
                icon: Icons.camera_alt_rounded,
                title: 'Capture Timetable (Camera)',
                subtitle: 'Snap a photo of your handwritten routine or whiteboard',
                onTap: () {
                  Navigator.pop(ctx);
                  _processImagePicker(context, ImageSource.camera);
                },
              ),

              // Option 2: Pick Gallery Photo
              _buildScanTile(
                ctx,
                icon: Icons.photo_library_rounded,
                title: 'Choose Photo from Gallery',
                subtitle: 'Select saved photos or screenshots of study routines',
                onTap: () {
                  Navigator.pop(ctx);
                  _processImagePicker(context, ImageSource.gallery);
                },
              ),

              // Option 3: Pick PDF File
              _buildScanTile(
                ctx,
                icon: Icons.picture_as_pdf_rounded,
                title: 'Upload Syllabus / Routine PDF',
                subtitle: 'Digital timetables, curriculum, or milestone documents',
                onTap: () {
                  Navigator.pop(ctx);
                  _processPdfPicker(context);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScanTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Icon(icon, color: AppColors.accentCyan, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textSecondary,
        size: 18,
      ),
      onTap: onTap,
    );
  }

  Future<void> _processImagePicker(
    BuildContext context,
    ImageSource source,
  ) async {
    final hasKey = await ApiKeyService.hasGeminiApiKey();
    if (!hasKey && context.mounted) {
      _showMissingKeyDialog(context);
      return;
    }

    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (pickedFile != null && context.mounted) {
        final bytes = await pickedFile.readAsBytes();
        final mimeType = pickedFile.path.endsWith('.png')
            ? 'image/png'
            : 'image/jpeg';

        await _runGeminiScan(
          context,
          bytes: bytes,
          mimeType: mimeType,
          sourceName: pickedFile.name,
        );
      }
    } catch (e) {
      if (context.mounted) {
        _showErrorSnackbar(context, 'Failed to pick image: $e');
      }
    }
  }

  Future<void> _processPdfPicker(BuildContext context) async {
    final hasKey = await ApiKeyService.hasGeminiApiKey();
    if (!hasKey && context.mounted) {
      _showMissingKeyDialog(context);
      return;
    }

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty && context.mounted) {
        final file = result.files.first;
        Uint8List? bytes = file.bytes;

        // If bytes is null on some platforms, read from path
        if (bytes == null && file.path != null) {
          bytes = await File(file.path!).readAsBytes();
        }

        if (bytes != null && context.mounted) {
          await _runGeminiScan(
            context,
            bytes: bytes,
            mimeType: 'application/pdf',
            sourceName: file.name,
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        _showErrorSnackbar(context, 'Failed to select PDF: $e');
      }
    }
  }

  Future<void> _runGeminiScan(
    BuildContext context, {
    required Uint8List bytes,
    required String mimeType,
    required String sourceName,
  }) async {
    // Show Loading Dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.surfaceBorder),
          ),
          content: const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: AppColors.accentCyan),
                SizedBox(height: 20),
                Text(
                  'Gemini 2.5 is Scanning Routine...',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Extracting daily missions, study blocks & deadlines.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final scanner = GeminiRoutineService();

    try {
      final extractedTasks = await scanner.scanRoutine(
        bytes: bytes,
        mimeType: mimeType,
      );

      // Dismiss loading dialog
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();

        // Push Review Screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RoutinePreviewScreen(
              extractedTasks: extractedTasks,
              sourceDescription: sourceName,
            ),
          ),
        );
      }
    } catch (e) {
      // Dismiss loading dialog
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();

        if (e is GeminiRoutineException && e.isAuthError) {
          _showMissingKeyDialog(context, customMessage: e.message);
        } else {
          _showErrorSnackbar(context, e.toString());
        }
      }
    }
  }

  void _showMissingKeyDialog(BuildContext context, {String? customMessage}) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.surfaceBorder),
        ),
        title: const Row(
          children: [
            Icon(Icons.key_rounded, color: AppColors.warning),
            SizedBox(width: 10),
            Text(
              'Gemini API Key Required',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Text(
          customMessage ??
              'To scan PDF routines and handwritten timetables, please configure your free Gemini API key in Settings.',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _openSettings(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.danger,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();

    if (provider.isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    final tasks = provider.filteredTasks;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                gradient: AppColors.grindGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.bolt_rounded,
                size: 20,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppStrings.appName,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  '${provider.totalPendingCount} pending • ${provider.overdueCount} overdue',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: provider.overdueCount > 0
                        ? AppColors.danger
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // AI Routine Scanner Button
          IconButton(
            icon: const Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.accentCyan,
            ),
            tooltip: 'Scan Routine (PDF / Photo)',
            onPressed: () => _showScanBottomSheet(context),
          ),
          // Simulate Loud Alarm Button
          IconButton(
            icon: const Icon(
              Icons.notifications_active_rounded,
              color: AppColors.accentAlert,
            ),
            tooltip: 'Simulate Loud Alarm',
            onPressed: () {
              final sampleTask = provider.allTasks.isNotEmpty
                  ? provider.allTasks.firstWhere(
                      (t) => !t.isCompleted,
                      orElse: () => provider.allTasks.first,
                    )
                  : null;
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AlarmRingScreen(
                    alarmId: 9999,
                    task: sampleTask,
                  ),
                  fullscreenDialog: true,
                ),
              );
            },
          ),
          // Settings Button
          IconButton(
            icon: const Icon(
              Icons.settings_outlined,
              color: AppColors.textSecondary,
            ),
            tooltip: 'Settings & Gemini Key',
            onPressed: () => _openSettings(context),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Today's Progress Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: ProgressCard(
                  completed: provider.todayCompletedCount,
                  total: provider.todayTotalCount,
                  overdue: provider.overdueCount,
                  progress: provider.todayProgress,
                ),
              ),
            ),

            // Horizontal Category Filter Bar
            SliverToBoxAdapter(
              child: CategoryFilterBar(
                categories: provider.categories,
                selectedCategory: provider.selectedCategory,
                onCategorySelected: provider.setCategoryFilter,
                onAddCategory: provider.addCategory,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),

            // Priority & Sort Controller Bar
            SliverToBoxAdapter(
              child: PrioritySortBar(
                selectedPriority: provider.selectedPriorityFilter,
                currentSort: provider.prioritySort,
                onPrioritySelected: provider.setPriorityFilter,
                onSortChanged: provider.setPrioritySort,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // Task List or Empty State
            if (tasks.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyTaskView(onAddTask: () => _openAddTask(context)),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final task = tasks[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: TaskCard(
                          task: task,
                          onToggleComplete: () =>
                              provider.toggleTaskCompleted(task.id),
                          onTap: () => _openEditTask(context, task),
                          onDelete: () {
                            provider.deleteTask(task.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Mission "${task.title}" deleted.'),
                                action: SnackBarAction(
                                  label: 'UNDO',
                                  textColor: AppColors.accentCyan,
                                  onPressed: () => provider.addTask(
                                    title: task.title,
                                    category: task.category,
                                    priority: task.priority,
                                    deadlineTime: task.deadlineTime,
                                    notifyFriendOnMiss: task.notifyFriendOnMiss,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                    childCount: tasks.length,
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // AI Scan FAB
          FloatingActionButton.small(
            heroTag: 'ai_scan_fab',
            onPressed: () => _showScanBottomSheet(context),
            backgroundColor: AppColors.surfaceElevated,
            foregroundColor: AppColors.accentCyan,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: AppColors.surfaceBorder),
            ),
            tooltip: 'Scan Routine (PDF/Photo)',
            child: const Icon(Icons.auto_awesome_rounded, size: 18),
          ),
          const SizedBox(height: 10),
          // Main Add FAB
          FloatingActionButton.extended(
            heroTag: 'add_task_fab',
            onPressed: () => _openAddTask(context),
            icon: const Icon(Icons.add_rounded, size: 22),
            label: const Text(
              'Lock In Grind',
              style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.3),
            ),
          ),
        ],
      ),
    );
  }
}
