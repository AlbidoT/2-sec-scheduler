import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/task.dart';
import 'providers/task_provider.dart';

// ───────────────────────── Constants ─────────────────────────
const Color kMatteBlack = Color(0xFF121212);
const Color kSmokyGrey = Color(0xFF1E1E1E);
const Color kOffWhite = Color(0xFFEBEBEB);
const Color kTechAccent = Color(0xFF00E5FF); // Electric Cyan
const Color kMutedGrey = Color(0xFF888888);

const List<String> kRecurrences = ['None', 'Daily', 'Weekly'];

class TaskStatusOption {
  final TaskStatus? status;
  final String label;
  TaskStatusOption(this.status, this.label);
}

final List<TaskStatusOption> kFilterOptions = [
  TaskStatusOption(null, 'All'),
  TaskStatusOption(TaskStatus.todo, 'To-Do'),
  TaskStatusOption(TaskStatus.inProgress, 'In Progress'),
  TaskStatusOption(TaskStatus.done, 'Done'),
];

final List<TaskStatusOption> kStatuses = [
  TaskStatusOption(TaskStatus.todo, 'To-Do'),
  TaskStatusOption(TaskStatus.inProgress, 'In Progress'),
  TaskStatusOption(TaskStatus.done, 'Done'),
];

String _getLabelForStatus(TaskStatus status) {
  return kStatuses.firstWhere((element) => element.status == status).label;
}

// ───────────────────────── Entry ─────────────────────────
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => TaskProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '2 sec Scheduler',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kMatteBlack,
        colorScheme: const ColorScheme.dark(
          primary: kTechAccent,
          surface: kSmokyGrey,
          onPrimary: kMatteBlack,
          onSurface: kOffWhite,
        ),
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
          bodyLarge: GoogleFonts.inter(color: kOffWhite, letterSpacing: 0.5),
          bodyMedium: GoogleFonts.inter(color: kOffWhite, letterSpacing: 0.5),
          titleLarge: GoogleFonts.inter(color: kOffWhite, letterSpacing: 0.5),
          titleMedium: GoogleFonts.inter(color: kOffWhite, letterSpacing: 0.5),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: kMatteBlack,
          foregroundColor: kTechAccent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.inter(
            color: kTechAccent,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: kSmokyGrey,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      home: const TaskScreen(),
    );
  }
}

// ───────────────────────── Task List Screen ─────────────────────────
class TaskScreen extends StatelessWidget {
  const TaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TaskProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('2 sec Scheduler'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: AnimatedOpacity(
            opacity: provider.isLoading ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: Container(
              height: 4.0,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: kTechAccent.withValues(alpha: 0.6),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const LinearProgressIndicator(
                backgroundColor: Colors.transparent,
                color: kTechAccent,
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // ── Search bar + Status filter ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                // Search
                Expanded(
                  child: TextField(
                    onChanged: provider.updateSearchQuery,
                    style: const TextStyle(color: kOffWhite),
                    decoration: InputDecoration(
                      labelText: 'Search tasks…',
                      labelStyle: const TextStyle(color: kMutedGrey),
                      prefixIcon: const Icon(Icons.search, color: kMutedGrey),
                      filled: true,
                      fillColor: kSmokyGrey,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: kTechAccent, width: 1.5),
                      ),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Status filter dropdown
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: kSmokyGrey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<TaskStatus?>(
                      value: provider.statusFilter,
                      icon: const Icon(Icons.filter_list, color: kTechAccent),
                      dropdownColor: kSmokyGrey,
                      items: kFilterOptions
                          .map((opt) => DropdownMenuItem<TaskStatus?>(
                                value: opt.status,
                                child: Text(opt.label, style: const TextStyle(color: kOffWhite)),
                              ))
                          .toList(),
                      onChanged: (v) {
                        provider.updateStatusFilter(v);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Task list ──
          Expanded(
            child: provider.tasks.isEmpty && !provider.isLoading
                ? const Center(
                    child: Text(
                      'No tasks found.',
                      style: TextStyle(
                        color: kMutedGrey,
                        fontSize: 16,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: provider.tasks.length,
                    itemBuilder: (context, index) {
                      final task = provider.tasks[index];
                      final blocked = provider.isTaskBlocked(task);
                      return _TaskCard(task: task, blocked: blocked);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: kTechAccent.withValues(alpha: 0.35),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () => _openTaskModal(context),
          backgroundColor: kSmokyGrey,
          child: const Icon(Icons.add, color: kOffWhite, size: 28),
        ),
      ),
    );
  }
}

// ───────────────────────── Task Card ─────────────────────────
class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.blocked});
  final Task task;
  final bool blocked;

  @override
  Widget build(BuildContext context) {
    final isDone = task.status == TaskStatus.done;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: kSmokyGrey,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          if (isDone)
            BoxShadow(
              color: kTechAccent.withValues(alpha: 0.15),
              blurRadius: 12,
              spreadRadius: 2,
            ),
          if (!isDone && !blocked)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
        ],
        border: Border.all(
          color: isDone ? kTechAccent.withValues(alpha: 0.4) : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: blocked ? null : () => _openTaskModal(context, task: task),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon
                Padding(
                  padding: const EdgeInsets.only(top: 2.0, right: 16.0),
                  child: Icon(
                    blocked 
                        ? Icons.lock_outline 
                        : (isDone ? Icons.check_circle : Icons.radio_button_unchecked),
                    color: blocked ? kMutedGrey : (isDone ? kTechAccent : kMutedGrey),
                    size: 26,
                  ),
                ),
                // Details
                Expanded(
                  child: Opacity(
                    opacity: blocked ? 0.45 : 1.0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 16,
                            color: isDone ? kMutedGrey : kOffWhite,
                            fontWeight: FontWeight.w600,
                            decoration: isDone ? TextDecoration.lineThrough : null,
                            decorationColor: kMutedGrey,
                          ),
                        ),
                        if (task.description.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            task.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, color: kMutedGrey),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _chip(_getLabelForStatus(task.status), isDone ? kTechAccent : kMutedGrey),
                            const SizedBox(width: 8),
                            _chip(
                              'Due: ${task.dueDate.day}/${task.dueDate.month}/${task.dueDate.year}',
                              kOffWhite,
                            ),
                            if (task.isRecurring && task.recurrenceType != 'None') ...[
                              const SizedBox(width: 8),
                              _chip('🔁 ${task.recurrenceType}', kTechAccent),
                            ],
                          ],
                        ),
                        if (blocked)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Row(
                              children: [
                                const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 14),
                                const SizedBox(width: 4),
                                const Text(
                                  'Blocked by another task',
                                  style: TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // Trailing logic
                if (!blocked)
                  Hero(
                    tag: 'delete_${task.id}',
                    child: Material(
                      type: MaterialType.transparency,
                      child: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        onPressed: () => Provider.of<TaskProvider>(
                          context,
                          listen: false,
                        ).deleteTask(task.id),
                        splashRadius: 24,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

// ───────────────────────── Add / Edit Modal ─────────────────────────
void _openTaskModal(BuildContext context, {Task? task}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent, // Allows rounded corners to show nicely with drop shadow
    builder: (ctx) => Container(
      decoration: const BoxDecoration(
        color: kMatteBlack,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: _TaskFormSheet(existingTask: task),
    ),
  );
}

class _TaskFormSheet extends StatefulWidget {
  const _TaskFormSheet({this.existingTask});
  final Task? existingTask;

  @override
  State<_TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<_TaskFormSheet> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  late DateTime _dueDate;
  late TaskStatus _status;
  String? _blockedById;
  late String _recurrence;
  bool _draftLoaded = false;

  bool get isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final t = widget.existingTask!;
      _titleCtrl.text = t.title;
      _descCtrl.text = t.description;
      _dueDate = t.dueDate;
      _status = t.status;
      _blockedById = t.blockedById;
      _recurrence = t.recurrenceType;
    } else {
      _dueDate = DateTime.now().add(const Duration(days: 1));
      _status = TaskStatus.todo;
      _recurrence = 'None';
      _loadDraft();
    }
  }

  Future<void> _loadDraft() async {
    final provider = Provider.of<TaskProvider>(context, listen: false);
    final draft = await provider.loadDraft();
    if (!_draftLoaded && mounted) {
      setState(() {
        _titleCtrl.text = draft['title'] ?? '';
        _descCtrl.text = draft['description'] ?? '';
        _draftLoaded = true;
      });
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _saveDraftRealTime() {
    if (!isEditing && mounted) {
      Provider.of<TaskProvider>(
        context,
        listen: false,
      ).saveDraft(_titleCtrl.text, _descCtrl.text);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: kTechAccent,
              onPrimary: kMatteBlack,
              surface: kSmokyGrey,
              onSurface: kOffWhite,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  InputDecoration _modalInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: kMutedGrey),
      filled: true,
      fillColor: kSmokyGrey,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kTechAccent, width: 1.5),
      ),
    );
  }

  Future<void> _submit() async {
    if (_titleCtrl.text.trim().isEmpty) return;
    final provider = Provider.of<TaskProvider>(context, listen: false);

    if (isEditing) {
      final updated = widget.existingTask!.copyWith(
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        dueDate: _dueDate,
        status: _status,
        blockedById: _blockedById,
        clearBlockedById: _blockedById == null || _blockedById!.isEmpty,
        isRecurring: _recurrence != 'None',
        recurrenceType: _recurrence,
      );
      await provider.updateTask(updated);
    } else {
      final newTask = Task(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        dueDate: _dueDate,
        status: _status,
        blockedById: (_blockedById != null && _blockedById!.isNotEmpty)
            ? _blockedById
            : null,
        isRecurring: _recurrence != 'None',
        recurrenceType: _recurrence,
      );
      await provider.addTask(newTask);
      await provider.clearDraft();
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TaskProvider>(context);
    final otherTasks = provider.allTasks
        .where((t) => t.id != widget.existingTask?.id)
        .toList();

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: kSmokyGrey,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),

            Text(
              isEditing ? 'EDIT TASK' : 'NEW TASK',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: kTechAccent,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 24),

            TextField(
              controller: _titleCtrl,
              onChanged: (_) => _saveDraftRealTime(),
              style: const TextStyle(color: kOffWhite),
              decoration: _modalInputDecoration('Title *'),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _descCtrl,
              onChanged: (_) => _saveDraftRealTime(),
              maxLines: 3,
              style: const TextStyle(color: kOffWhite),
              decoration: _modalInputDecoration('Description'),
            ),
            const SizedBox(height: 16),

            Container(
              decoration: BoxDecoration(
                color: kSmokyGrey,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: const Icon(Icons.calendar_today, color: kTechAccent),
                title: Text(
                  'Due: ${_dueDate.day}/${_dueDate.month}/${_dueDate.year}',
                  style: const TextStyle(color: kOffWhite),
                ),
                trailing: TextButton(
                  onPressed: _pickDate,
                  child: const Text('Change', style: TextStyle(color: kTechAccent, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<TaskStatus>(
              initialValue: _status,
              dropdownColor: kSmokyGrey,
              style: const TextStyle(color: kOffWhite),
              decoration: _modalInputDecoration('Status'),
              icon: const Icon(Icons.arrow_drop_down, color: kTechAccent),
              items: kStatuses
                  .map((opt) => DropdownMenuItem(
                        value: opt.status!,
                        child: Text(opt.label),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _status = v);
              },
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: _recurrence,
              dropdownColor: kSmokyGrey,
              style: const TextStyle(color: kOffWhite),
              decoration: _modalInputDecoration('Recurrence'),
              icon: const Icon(Icons.arrow_drop_down, color: kTechAccent),
              items: kRecurrences
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _recurrence = v);
              },
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: _blockedById,
              dropdownColor: kSmokyGrey,
              style: const TextStyle(color: kOffWhite),
              decoration: _modalInputDecoration('Blocked By (optional)'),
              icon: const Icon(Icons.arrow_drop_down, color: kTechAccent),
              items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text('None'),
                ),
                ...otherTasks.map(
                  (t) => DropdownMenuItem<String>(
                    value: t.id,
                    child: Text(t.title, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
              onChanged: (v) => setState(() => _blockedById = v),
            ),
            const SizedBox(height: 32),

            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: provider.isLoading
                    ? []
                     : [
                        BoxShadow(
                          color: kTechAccent.withValues(alpha: 0.3),
                          blurRadius: 15,
                          spreadRadius: 2,
                        )
                      ],
              ),
              child: ElevatedButton.icon(
                onPressed: provider.isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kTechAccent,
                  foregroundColor: kMatteBlack,
                  disabledBackgroundColor: kSmokyGrey,
                  disabledForegroundColor: kMutedGrey,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                icon: provider.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: kTechAccent,
                        ),
                      )
                    : Icon(isEditing ? Icons.save : Icons.add, size: 24),
                label: Text(
                  provider.isLoading
                      ? 'PROCESSING…'
                      : isEditing
                      ? 'UPDATE TASK'
                      : 'INITIALIZE TASK',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
