import 'dart:convert';

import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ---------------------------------------------------------------------------
// Bootstrap
// ---------------------------------------------------------------------------

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

// ---------------------------------------------------------------------------
// App
// ---------------------------------------------------------------------------

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo App',
      theme: buildAppTheme(),
      home: const TodoPage(),
    );
  }
}

// ---------------------------------------------------------------------------
// Theme — warm, flat palette in the style of Todoist
// ---------------------------------------------------------------------------

class AppColors {
  static const brand = Color(0xFFE44332);       // Todoist red
  static const brandSoft = Color(0xFFFFEFE5);   // peach tint
  static const ink = Color(0xFF25221E);         // warm near-black
  static const inkMuted = Color(0xFF6B655F);    // warm grey text
  static const canvas = Color(0xFFFEFDFC);      // page background
  static const fill = Color(0xFFF2EFED);        // inputs, tracks, AI bubbles
  static const hairline = Color(0xFFEAE6E2);    // borders and dividers
  static const priorityHigh = Color(0xFFD1453B);
  static const priorityMedium = Color(0xFFEB8909);
  static const priorityLow = Color(0xFF246FE0);
  static const priorityNone = Color(0xFF9A948E);
}

ThemeData buildAppTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.brand,
    onPrimary: Colors.white,
    primaryContainer: AppColors.brandSoft,
    onPrimaryContainer: AppColors.ink,
    secondary: AppColors.inkMuted,
    onSecondary: Colors.white,
    secondaryContainer: AppColors.brandSoft,
    onSecondaryContainer: AppColors.brand,
    error: AppColors.priorityHigh,
    onError: Colors.white,
    surface: AppColors.canvas,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.inkMuted,
    surfaceContainerHighest: AppColors.fill,
    outline: Color(0xFFC9C4BE),
    outlineVariant: AppColors.hairline,
    inversePrimary: Color(0xFFFFADA4),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.canvas,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.canvas,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
          fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.ink),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.hairline),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.hairline),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.brand,
      linearTrackColor: AppColors.fill,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.brand, width: 1.5),
      ),
    ),
  );
}

/// Todoist-style priority colour for the round checkbox.
Color priorityColor(String priority) {
  switch (priority.trim().toLowerCase()) {
    case 'high':   return AppColors.priorityHigh;
    case 'medium': return AppColors.priorityMedium;
    case 'low':    return AppColors.priorityLow;
    default:       return AppColors.priorityNone;
  }
}

// ---------------------------------------------------------------------------
// GTD Stage
// ---------------------------------------------------------------------------

enum GtdStage { capture, clarify, organize, reflect, engage }

extension GtdStageExtension on GtdStage {
  String get label {
    switch (this) {
      case GtdStage.capture:  return 'Capture';
      case GtdStage.clarify:  return 'Clarify';
      case GtdStage.organize: return 'Organize';
      case GtdStage.reflect:  return 'Reflect';
      case GtdStage.engage:   return 'Engage';
    }
  }

  IconData get icon {
    switch (this) {
      case GtdStage.capture:  return Icons.inbox_outlined;
      case GtdStage.clarify:  return Icons.help_outline;
      case GtdStage.organize: return Icons.sort_outlined;
      case GtdStage.reflect:  return Icons.visibility_outlined;
      case GtdStage.engage:   return Icons.rocket_launch_outlined;
    }
  }

  Color get color {
    switch (this) {
      case GtdStage.capture:  return Colors.blueGrey.shade600;
      case GtdStage.clarify:  return Colors.orange.shade800;
      case GtdStage.organize: return Colors.blue.shade700;
      case GtdStage.reflect:  return Colors.purple.shade600;
      case GtdStage.engage:   return Colors.green.shade700;
    }
  }

  /// Label shown on the action chip when the stage is actionable via AI.
  String get actionLabel {
    switch (this) {
      case GtdStage.capture:  return 'Clarify with AI';
      case GtdStage.clarify:  return 'Organize with AI';
      case GtdStage.organize: return 'Reflect with AI';
      default:                return label;
    }
  }

  bool get isAiActionable =>
      this == GtdStage.capture ||
      this == GtdStage.clarify ||
      this == GtdStage.organize;

  bool get isFinal => this == GtdStage.engage;
}

// ---------------------------------------------------------------------------
// Eisenhower Quadrant
// ---------------------------------------------------------------------------

enum EisenhowerQuadrant { doNow, schedule, delegate, eliminate }

extension EisenhowerQuadrantExtension on EisenhowerQuadrant {
  String get label {
    switch (this) {
      case EisenhowerQuadrant.doNow:     return 'Do';
      case EisenhowerQuadrant.schedule:  return 'Schedule';
      case EisenhowerQuadrant.delegate:  return 'Delegate';
      case EisenhowerQuadrant.eliminate: return 'Eliminate';
    }
  }

  String get description {
    switch (this) {
      case EisenhowerQuadrant.doNow:
        return 'Urgent & Important — do this now';
      case EisenhowerQuadrant.schedule:
        return 'Not Urgent & Important — plan a time for it';
      case EisenhowerQuadrant.delegate:
        return 'Urgent & Not Important — hand it off';
      case EisenhowerQuadrant.eliminate:
        return 'Not Urgent & Not Important — drop it';
    }
  }

  IconData get icon {
    switch (this) {
      case EisenhowerQuadrant.doNow:     return Icons.bolt;
      case EisenhowerQuadrant.schedule:  return Icons.calendar_today_outlined;
      case EisenhowerQuadrant.delegate:  return Icons.person_outline;
      case EisenhowerQuadrant.eliminate: return Icons.block_outlined;
    }
  }

  Color get color {
    switch (this) {
      case EisenhowerQuadrant.doNow:     return Colors.red.shade600;
      case EisenhowerQuadrant.schedule:  return Colors.blue.shade600;
      case EisenhowerQuadrant.delegate:  return Colors.amber.shade700;
      case EisenhowerQuadrant.eliminate: return Colors.grey.shade600;
    }
  }

  /// Only Do and Schedule move to Engage.
  bool get movesToEngage =>
      this == EisenhowerQuadrant.doNow || this == EisenhowerQuadrant.schedule;
}



enum CommentAuthor { ai, user }

class TaskComment {
  final CommentAuthor author;
  final String text;
  final DateTime createdAt;

  TaskComment({required this.author, required this.text, DateTime? createdAt})
      : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'author': author.name,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TaskComment.fromJson(Map<String, dynamic> json) => TaskComment(
        author: CommentAuthor.values.firstWhere(
          (a) => a.name == json['author'],
          orElse: () => CommentAuthor.ai,
        ),
        text: (json['text'] as String?) ?? '',
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? ''),
      );
}

// ---------------------------------------------------------------------------
// Task model
// ---------------------------------------------------------------------------

class Task {
  String title;
  bool isDone;
  GtdStage stage;

  // Set by AI during Clarify
  String description;

  // Set by AI during Organize
  String nextAction;
  String dependencies;
  String priority;

  // Set by AI during Reflect
  EisenhowerQuadrant? eisenhowerQuadrant;

  // Set by the user during Engage (time blocked on the calendar)
  DateTime? scheduledStart;
  int scheduledMinutes = 0;

  /// e.g. "Tue, Jun 3 · 2:00 PM – 2:30 PM". Empty when nothing is scheduled.
  String get scheduledLabel {
    final start = scheduledStart;
    if (start == null) return '';
    final end = start.add(Duration(minutes: scheduledMinutes));
    return '${DateFormat('EEE, MMM d · h:mm a').format(start)}'
        ' – ${DateFormat('h:mm a').format(end)}';
  }

  /// An Engage task must have time blocked before it can be completed.
  bool get needsSchedule =>
      stage == GtdStage.engage && scheduledStart == null;

  final DateTime createdAt;
  final List<TaskComment> clarifyComments;
  final List<TaskComment> organizeComments;
  final List<TaskComment> reflectComments;

  Task({required this.title, DateTime? createdAt})
      : isDone = false,
        stage = GtdStage.capture,
        description = '',
        nextAction = '',
        dependencies = '',
        priority = '',
        eisenhowerQuadrant = null,
        createdAt = createdAt ?? DateTime.now(),
        clarifyComments = [],
        organizeComments = [],
        reflectComments = [];

  Map<String, dynamic> toJson() => {
        'title': title,
        'isDone': isDone,
        'stage': stage.name,
        'description': description,
        'nextAction': nextAction,
        'dependencies': dependencies,
        'priority': priority,
        'quadrant': eisenhowerQuadrant?.name,
        'scheduledStart': scheduledStart?.toIso8601String(),
        'scheduledMinutes': scheduledMinutes,
        'createdAt': createdAt.toIso8601String(),
        'clarifyComments': clarifyComments.map((c) => c.toJson()).toList(),
        'organizeComments': organizeComments.map((c) => c.toJson()).toList(),
        'reflectComments': reflectComments.map((c) => c.toJson()).toList(),
      };

  /// Tolerant of missing or unknown fields so older saved data keeps loading.
  factory Task.fromJson(Map<String, dynamic> json) {
    List<TaskComment> comments(Object? raw) => (raw is List)
        ? raw
            .whereType<Map<String, dynamic>>()
            .map(TaskComment.fromJson)
            .toList()
        : <TaskComment>[];

    final task = Task(
      title: (json['title'] as String?) ?? '',
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? ''),
    )
      ..isDone = json['isDone'] == true
      ..stage = GtdStage.values.firstWhere(
        (g) => g.name == json['stage'],
        orElse: () => GtdStage.capture,
      )
      ..description = (json['description'] as String?) ?? ''
      ..nextAction = (json['nextAction'] as String?) ?? ''
      ..dependencies = (json['dependencies'] as String?) ?? ''
      ..priority = (json['priority'] as String?) ?? ''
      ..eisenhowerQuadrant = EisenhowerQuadrant.values
          .where((q) => q.name == json['quadrant'])
          .firstOrNull
      ..scheduledStart =
          DateTime.tryParse((json['scheduledStart'] as String?) ?? '')
      ..scheduledMinutes = (json['scheduledMinutes'] as int?) ?? 0;

    task.clarifyComments.addAll(comments(json['clarifyComments']));
    task.organizeComments.addAll(comments(json['organizeComments']));
    task.reflectComments.addAll(comments(json['reflectComments']));
    return task;
  }

  /// All comments across all sessions, for the comment count badge.
  List<TaskComment> get allComments =>
      [...clarifyComments, ...organizeComments, ...reflectComments];

  String get formattedDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDay = DateTime(createdAt.year, createdAt.month, createdAt.day);
    final time = DateFormat('h:mm a').format(createdAt);
    if (taskDay == today) return 'Today at $time';
    if (taskDay == today.subtract(const Duration(days: 1))) {
      return 'Yesterday at $time';
    }
    return '${DateFormat('MMM d, yyyy').format(createdAt)} at $time';
  }
}

// ---------------------------------------------------------------------------
// Local storage — tasks are saved as one JSON string in shared_preferences
// ---------------------------------------------------------------------------

class TaskStore {
  static const _key = 'tasks_v1';

  static Future<List<Task>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw) as List;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Task.fromJson)
          .toList();
    } catch (_) {
      // Keep the unreadable data aside instead of silently overwriting it.
      await prefs.setString('${_key}_corrupt', raw);
      return [];
    }
  }

  static Future<void> save(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(tasks.map((t) => t.toJson()).toList()));
  }
}

// ---------------------------------------------------------------------------
// Gemini service
// ---------------------------------------------------------------------------

class GeminiService {
  static const _storageKey = 'gemini_api_key';
  static final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: true),
  );

  static Future<String?> getApiKey() => _storage.read(key: _storageKey);
  static Future<void> saveApiKey(String key) =>
      _storage.write(key: _storageKey, value: key.trim());
  static Future<void> clearApiKey() => _storage.delete(key: _storageKey);
  static Future<bool> hasApiKey() => _storage.containsKey(key: _storageKey);

  static Future<String> _call({
    required Content systemInstruction,
    required List<TaskComment> history,
    required String bootstrapMessage,
  }) async {
    final key = await getApiKey();
    if (key == null || key.isEmpty) {
      throw GeminiException('No API key set. Add one in Settings.');
    }

    final contents = <Content>[];
    if (history.isEmpty) {
      contents.add(Content.text(bootstrapMessage));
    } else {
      for (final c in history) {
        if (c.author == CommentAuthor.ai) {
          contents.add(Content.model([TextPart(c.text)]));
        } else {
          contents.add(Content.text(c.text));
        }
      }
    }

    try {
      final model = GenerativeModel(
        model: 'gemini-3.5-flash-lite',
        apiKey: key,
        systemInstruction: systemInstruction,
      );
      final response = await model.generateContent(contents);
      final text = response.text;
      if (text == null || text.isEmpty) {
        throw GeminiException('Gemini returned an empty response.');
      }
      return text.trim();
    } on GenerativeAIException catch (e) {
      throw GeminiException('Gemini error: ${e.message}');
    } catch (e) {
      throw GeminiException('Unexpected error: $e');
    }
  }

  /// Clarify session — grills user to understand what the task is.
  /// Signals completion with [CLARIFIED] and embeds description in [DESC]...[/DESC].
  static Future<String> clarify({
    required String taskTitle,
    required List<TaskComment> history,
  }) =>
      _call(
        systemInstruction: Content.system('''
You are a GTD clarification coach embedded in a todo app.
Your job is to help the user clarify a captured task using a moderate grilling approach — curious and direct, not aggressive.

The task is: "$taskTitle"

Rules:
1. Ask ONE focused question at a time.
2. Probe: what exactly needs to happen, what done looks like, blockers, dependencies, first next action.
3. Warm but firm tone.
4. After 3–5 exchanges, when the task is well-defined:
   a. Write a concise description (2–4 sentences) in [DESC]...[/DESC] tokens.
   b. Add a short friendly closing sentence.
   c. End with [CLARIFIED].
   Example:
   [DESC]Call the accountant to get Q3 figures. Goal: signed-off expense report by Friday. First action: find the accountant's number in email.[/DESC]
   Great, we have a clear picture now!
   [CLARIFIED]
5. Only add [CLARIFIED] when genuinely confident. Never prematurely.
6. Do not mention GTD stages or that you are an AI.
'''),
        history: history,
        bootstrapMessage: 'Please start clarifying my task.',
      );

  /// Organize session — extracts next action, dependencies, priority.
  /// Signals completion with [ORGANIZED] and embeds data in structured tokens.
  static Future<String> organize({
    required String taskTitle,
    required String taskDescription,
    required List<TaskComment> history,
  }) =>
      _call(
        systemInstruction: Content.system('''
You are a GTD organize coach embedded in a todo app.
The user has already clarified their task. Now help them organize it by identifying three things: the immediate next action, any dependencies, and the priority.

Task: "$taskTitle"
Description: "$taskDescription"

Rules:
1. Ask ONE focused question at a time.
2. First ask about the immediate next physical action — the very next concrete step the user can take.
3. Then ask about dependencies — is anything or anyone blocking this, or does something else need to happen first?
4. Then ask about priority — how urgent and important is this relative to other work (High / Medium / Low)?
5. Keep questions short and direct. Do not ask all three at once.
6. After you have clear answers for all three, summarise what you have captured and end with [ORGANIZED], embedding the values in structured tokens exactly like this:
   [NEXT_ACTION]Book a call with the accountant[/NEXT_ACTION]
   [DEPENDENCIES]Waiting for finance to send the invoice list[/DEPENDENCIES]
   [PRIORITY]High[/PRIORITY]
   Looks like this task is well organised and ready to go!
   [ORGANIZED]
7. Only add [ORGANIZED] when you have all three values confirmed. Never prematurely.
8. Do not mention GTD stages or that you are an AI.
'''),
        history: history,
        bootstrapMessage: 'Please start organizing my task.',
      );
  /// Reflect session — Eisenhower matrix grilling.
  /// Signals completion with [REFLECTED] and embeds quadrant in [QUADRANT]...[/QUADRANT].
  static Future<String> reflect({
    required String taskTitle,
    required String taskDescription,
    required String nextAction,
    required String priority,
    required List<TaskComment> history,
  }) =>
      _call(
        systemInstruction: Content.system('''
You are a GTD reflection coach using the Eisenhower Matrix to help the user decide how to handle their task.

The Eisenhower Matrix has four quadrants:
- Do (Urgent + Important): needs to be done now by the user
- Schedule (Not Urgent + Important): important but can be planned for later
- Delegate (Urgent + Not Important): needs doing soon but someone else can do it
- Eliminate (Not Urgent + Not Important): not worth doing at all

Task: "$taskTitle"
Description: "$taskDescription"
Next Action: "$nextAction"
Priority from organize: "$priority"

Rules:
1. Ask ONE focused question at a time.
2. First ask about urgency — does this need to happen today or this week, or can it wait?
3. Then ask about importance — does this directly move the needle on key goals, or is it just noise?
4. Use the user's answers to place the task in the correct quadrant.
5. After 2–3 exchanges, when you have a clear picture:
   a. Explain which quadrant you are placing it in and why, in one or two sentences.
   b. Embed the quadrant token — use exactly one of: Do, Schedule, Delegate, Eliminate.
   c. End with [REFLECTED].
   Example format:
   This task is urgent and directly tied to your goals, so I'm placing it in Do — act on it now.
   [QUADRANT]Do[/QUADRANT]
   [REFLECTED]
6. Only add [REFLECTED] when confident. Never prematurely.
7. Do not mention GTD, the Eisenhower Matrix by name, or that you are an AI. Just ask and reason naturally.
'''),
        history: history,
        bootstrapMessage: 'Please start the reflection on my task.',
      );
}

class GeminiException implements Exception {
  final String message;
  const GeminiException(this.message);
  @override
  String toString() => message;
}

// ---------------------------------------------------------------------------
// Shared AI chat page base — reused by ClarifyPage and OrganizePage
// ---------------------------------------------------------------------------

class _AiChatPage extends StatefulWidget {
  final Task task;
  final List<TaskComment> comments;
  final String pageTitle;
  final String completionBannerText;
  final Future<String> Function(List<TaskComment> history) callAi;
  final bool Function(String response) isComplete;
  final void Function(String response) onComplete;
  final VoidCallback onStageChanged;
  final Widget Function(BuildContext context, Task task)? metadataBuilder;

  const _AiChatPage({
    required this.task,
    required this.comments,
    required this.pageTitle,
    required this.completionBannerText,
    required this.callAi,
    required this.isComplete,
    required this.onComplete,
    required this.onStageChanged,
    this.metadataBuilder,
  });

  @override
  State<_AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<_AiChatPage> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  bool _loading = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    if (widget.comments.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _askAi());
    } else {
      // Resuming — check if already completed
      _done = widget.isComplete('');
    }
  }

  Future<void> _askAi() async {
    if (_loading) return;
    setState(() => _loading = true);

    try {
      final response = await widget.callAi(widget.comments);
      final complete = widget.isComplete(response);

      // Strip all structural tokens for display
      final cleanText = response
          .replaceAll(RegExp(r'\[DESC\].*?\[/DESC\]', dotAll: true), '')
          .replaceAll(RegExp(r'\[NEXT_ACTION\].*?\[/NEXT_ACTION\]', dotAll: true), '')
          .replaceAll(RegExp(r'\[DEPENDENCIES\].*?\[/DEPENDENCIES\]', dotAll: true), '')
          .replaceAll(RegExp(r'\[PRIORITY\].*?\[/PRIORITY\]', dotAll: true), '')
          .replaceAll(RegExp(r'\[QUADRANT\].*?\[/QUADRANT\]', dotAll: true), '')
          .replaceAll('[CLARIFIED]', '')
          .replaceAll('[ORGANIZED]', '')
          .replaceAll('[REFLECTED]', '')
          .trim();

      widget.comments.add(
        TaskComment(author: CommentAuthor.ai, text: cleanText),
      );

      if (complete) {
        widget.onComplete(response);
        widget.onStageChanged();
      }

      if (!mounted) return;
      setState(() {
        _loading = false;
        _done = complete;
      });
      _scrollToBottom();
    } on GeminiException catch (e) {
      if (!mounted) return;
      widget.comments.add(
        TaskComment(author: CommentAuthor.ai, text: '⚠️ ${e.message}'),
      );
      setState(() => _loading = false);
      _scrollToBottom();
    }
  }

  Future<void> _sendReply() async {
    final text = _input.text.trim();
    if (text.isEmpty || _loading || _done) return;
    widget.comments.add(TaskComment(author: CommentAuthor.user, text: text));
    _input.clear();
    setState(() {});
    _scrollToBottom();
    await _askAi();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final task = widget.task;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.pageTitle, style: const TextStyle(fontSize: 16)),
            Text(
              task.title,
              style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: task.stage.color,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(task.stage.icon, size: 12, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(task.stage.label,
                        style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Completion banner
          if (_done) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: Colors.green.shade50,
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.completionBannerText,
                      style: TextStyle(
                          color: Colors.green.shade800,
                          fontWeight: FontWeight.w500,
                          fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.metadataBuilder != null)
              widget.metadataBuilder!(context, task),
          ],

          // Chat thread
          Expanded(
            child: widget.comments.isEmpty && _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(16),
                    itemCount: widget.comments.length,
                    itemBuilder: (_, i) =>
                        _buildBubble(widget.comments[i], colorScheme),
                  ),
          ),

          // Typing indicator
          if (_loading)
            Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: colorScheme.secondary),
                  ),
                  const SizedBox(width: 8),
                  Text('AI is thinking…',
                      style: TextStyle(
                          fontSize: 12, color: colorScheme.onSurfaceVariant)),
                ],
              ),
            ),

          // Input / done button
          if (!_done)
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
              decoration: const BoxDecoration(
                color: AppColors.canvas,
                border: Border(top: BorderSide(color: AppColors.hairline)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      onSubmitted: (_) => _sendReply(),
                      maxLines: null,
                      maxLength: 500,
                      decoration: InputDecoration(
                        hintText: 'Reply to AI…',
                        counterText: '',
                        filled: true,
                        fillColor: AppColors.fill,
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _loading ? null : _sendReply,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.all(14),
                      shape: const CircleBorder(),
                    ),
                    child: const Icon(Icons.send, size: 20),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back to Tasks'),
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBubble(TaskComment comment, ColorScheme colorScheme) {
    final isUser = comment.author == CommentAuthor.user;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            CircleAvatar(
              radius: 14,
              backgroundColor: colorScheme.secondaryContainer,
              child: Icon(Icons.auto_awesome,
                  size: 14, color: colorScheme.onSecondaryContainer),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Text(
                  isUser ? 'You' : 'AI Coach',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isUser
                        ? colorScheme.primaryContainer
                        : colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(isUser ? 16 : 4),
                      bottomRight: Radius.circular(isUser ? 4 : 16),
                    ),
                  ),
                  child: Text(
                    comment.text,
                    style: TextStyle(
                      color: isUser
                          ? colorScheme.onPrimaryContainer
                          : colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 14,
              backgroundColor: colorScheme.primaryContainer,
              child: Icon(Icons.person,
                  size: 14, color: colorScheme.onPrimaryContainer),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// ClarifyPage
// ---------------------------------------------------------------------------

class ClarifyPage extends StatelessWidget {
  final Task task;
  final VoidCallback onStageChanged;

  const ClarifyPage({
    super.key,
    required this.task,
    required this.onStageChanged,
  });

  static String _extractToken(String response, String tag) {
    final regex = RegExp('\\[$tag\\](.*?)\\[/$tag\\]', dotAll: true);
    return regex.firstMatch(response)?.group(1)?.trim() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return _AiChatPage(
      task: task,
      comments: task.clarifyComments,
      pageTitle: 'Clarify Task',
      completionBannerText: 'Task clarified — moved to Clarify stage.',
      callAi: (history) =>
          GeminiService.clarify(taskTitle: task.title, history: history),
      isComplete: (response) => response.contains('[CLARIFIED]'),
      onComplete: (response) {
        final desc = _extractToken(response, 'DESC');
        if (desc.isNotEmpty) task.description = desc;
        task.stage = GtdStage.clarify;
      },
      onStageChanged: onStageChanged,
      metadataBuilder: (ctx, t) => t.description.isNotEmpty
          ? _MetadataPanel(
              items: [_MetaItem(icon: Icons.description_outlined, label: 'Description', value: t.description)],
            )
          : const SizedBox.shrink(),
    );
  }
}

// ---------------------------------------------------------------------------
// OrganizePage
// ---------------------------------------------------------------------------

class OrganizePage extends StatelessWidget {
  final Task task;
  final VoidCallback onStageChanged;

  const OrganizePage({
    super.key,
    required this.task,
    required this.onStageChanged,
  });

  static String _extractToken(String response, String tag) {
    final regex = RegExp('\\[$tag\\](.*?)\\[/$tag\\]', dotAll: true);
    return regex.firstMatch(response)?.group(1)?.trim() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return _AiChatPage(
      task: task,
      comments: task.organizeComments,
      pageTitle: 'Organize Task',
      completionBannerText: 'Task organised — moved to Organize stage.',
      callAi: (history) => GeminiService.organize(
        taskTitle: task.title,
        taskDescription: task.description,
        history: history,
      ),
      isComplete: (response) => response.contains('[ORGANIZED]'),
      onComplete: (response) {
        final nextAction   = _extractToken(response, 'NEXT_ACTION');
        final dependencies = _extractToken(response, 'DEPENDENCIES');
        final priority     = _extractToken(response, 'PRIORITY');
        if (nextAction.isNotEmpty)   task.nextAction   = nextAction;
        if (dependencies.isNotEmpty) task.dependencies = dependencies;
        if (priority.isNotEmpty)     task.priority     = priority;
        task.stage = GtdStage.organize;
      },
      onStageChanged: onStageChanged,
      metadataBuilder: (ctx, t) => _MetadataPanel(
        items: [
          if (t.nextAction.isNotEmpty)
            _MetaItem(icon: Icons.arrow_right_alt, label: 'Next Action', value: t.nextAction),
          if (t.dependencies.isNotEmpty)
            _MetaItem(icon: Icons.link_outlined, label: 'Dependencies', value: t.dependencies),
          if (t.priority.isNotEmpty)
            _MetaItem(icon: Icons.flag_outlined, label: 'Priority', value: t.priority),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// ReflectPage
// ---------------------------------------------------------------------------

class ReflectPage extends StatelessWidget {
  final Task task;
  final VoidCallback onStageChanged;

  const ReflectPage({
    super.key,
    required this.task,
    required this.onStageChanged,
  });

  static String _extractToken(String response, String tag) {
    final regex = RegExp('\\[$tag\\](.*?)\\[/$tag\\]', dotAll: true);
    return regex.firstMatch(response)?.group(1)?.trim() ?? '';
  }

  static EisenhowerQuadrant? _parseQuadrant(String value) {
    switch (value.trim().toLowerCase()) {
      case 'do':        return EisenhowerQuadrant.doNow;
      case 'schedule':  return EisenhowerQuadrant.schedule;
      case 'delegate':  return EisenhowerQuadrant.delegate;
      case 'eliminate': return EisenhowerQuadrant.eliminate;
      default:          return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AiChatPage(
      task: task,
      comments: task.reflectComments,
      pageTitle: 'Reflect on Task',
      completionBannerText: 'Reflection complete — task placed in Eisenhower matrix.',
      callAi: (history) => GeminiService.reflect(
        taskTitle: task.title,
        taskDescription: task.description,
        nextAction: task.nextAction,
        priority: task.priority,
        history: history,
      ),
      isComplete: (response) => response.contains('[REFLECTED]'),
      onComplete: (response) {
        final quadrantStr = _extractToken(response, 'QUADRANT');
        final quadrant = _parseQuadrant(quadrantStr);
        if (quadrant != null) {
          task.eisenhowerQuadrant = quadrant;
          if (quadrant.movesToEngage) {
            task.stage = GtdStage.engage;
          } else {
            // Delegate / Eliminate — mark done and stay at Reflect
            task.stage = GtdStage.reflect;
            task.isDone = true;
          }
        } else {
          task.stage = GtdStage.reflect;
        }
      },
      onStageChanged: onStageChanged,
      metadataBuilder: (ctx, t) {
        final q = t.eisenhowerQuadrant;
        if (q == null) return const SizedBox.shrink();
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          color: q.color.withValues(alpha: 0.08),
          child: Row(
            children: [
              Icon(q.icon, size: 18, color: q.color),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(q.label,
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: q.color)),
                    Text(q.description,
                        style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(ctx).colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}



class _MetaItem {
  final IconData icon;
  final String label;
  final String value;
  const _MetaItem({required this.icon, required this.label, required this.value});
}

class _MetadataPanel extends StatelessWidget {
  final List<_MetaItem> items;
  const _MetadataPanel({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      color: colorScheme.surfaceContainerHighest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(item.icon, size: 14, color: colorScheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Text('${item.label}: ',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurfaceVariant)),
              Expanded(
                child: Text(item.value,
                    style: TextStyle(
                        fontSize: 12, color: colorScheme.onSurface)),
              ),
            ],
          ),
        )).toList(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Settings screen
// ---------------------------------------------------------------------------

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _keyController = TextEditingController();
  bool _hasKey = false;
  bool _obscure = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    final has = await GeminiService.hasApiKey();
    if (!mounted) return;
    setState(() => _hasKey = has);
  }

  Future<void> _save() async {
    final key = _keyController.text.trim();
    if (key.isEmpty) return;
    setState(() => _saving = true);
    await GeminiService.saveApiKey(key);
    _keyController.clear();
    if (!mounted) return;
    setState(() { _saving = false; _hasKey = true; });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('API key saved securely.')),
    );
  }

  Future<void> _clear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove API Key'),
        content: const Text('This will delete the stored key.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remove')),
        ],
      ),
    );
    if (confirmed != true) return;
    await GeminiService.clearApiKey();
    if (!mounted) return;
    setState(() => _hasKey = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('API key removed.')),
    );
  }

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI API Key'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    _hasKey ? Icons.check_circle : Icons.cancel_outlined,
                    color: _hasKey ? Colors.green : colorScheme.error,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _hasKey ? 'Gemini API key is stored' : 'No API key stored',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  if (_hasKey) ...[
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _clear,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Remove'),
                      style: TextButton.styleFrom(foregroundColor: colorScheme.error),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(_hasKey ? 'Replace API Key' : 'Enter API Key',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            'Your key is stored using the platform secure keychain. It is never logged or transmitted anywhere except directly to the Gemini API.',
            style: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _keyController,
            obscureText: _obscure,
            decoration: InputDecoration(
              labelText: 'Gemini API Key',
              hintText: 'AIza…',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(width: 16, height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.save_outlined),
            label: Text(_saving ? 'Saving…' : 'Save Key'),
          ),
          const SizedBox(height: 32),
          Card(
            color: colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(Icons.info_outline, size: 18, color: colorScheme.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Text('How to get a key',
                        style: TextStyle(fontWeight: FontWeight.w600, color: colorScheme.onSurfaceVariant)),
                  ]),
                  const SizedBox(height: 8),
                  Text(
                    '1. Go to aistudio.google.com\n'
                    '2. Sign in with your Google account\n'
                    '3. Click "Get API key" → "Create API key"\n'
                    '4. Copy the key and paste it above',
                    style: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Todo page
// ---------------------------------------------------------------------------

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> with WidgetsBindingObserver {
  final List<Task> _tasks = [];
  bool _loaded = false;
  final int _maxTasks = 10;
  final TextEditingController _controller = TextEditingController();
  final Set<Task> _expanded = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final saved = await TaskStore.load();
    if (!mounted) return;
    // Use super.setState so loading itself does not trigger a save.
    super.setState(() {
      _tasks
        ..clear()
        ..addAll(saved);
      _loaded = true;
    });
  }

  /// Every change to the task list goes through setState, so saving here
  /// keeps storage in sync without a save call at each edit.
  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    if (_loaded) TaskStore.save(_tasks);
  }

  /// AI chats edit tasks directly. Save when the app leaves the foreground so
  /// a half-finished conversation is kept.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_loaded && state != AppLifecycleState.resumed) {
      TaskStore.save(_tasks);
    }
  }

  void _toggleExpanded(Task task) {
    setState(() {
      if (!_expanded.remove(task)) _expanded.add(task);
    });
  }

  void _addTask() {
    final title = _controller.text.trim();
    if (title.isEmpty || !_loaded) return;
    if (_tasks.length >= _maxTasks) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You can only add up to 10 tasks.')),
      );
      return;
    }
    setState(() {
      _tasks.add(Task(title: title));
      _controller.clear();
    });
  }

  void _toggleTask(Task task) => setState(() => task.isDone = !task.isDone);
  void _deleteTask(Task task) => setState(() => _tasks.remove(task));

  void _openAiPage(Task task) {
    final Widget page;
    if (task.stage == GtdStage.capture) {
      page = ClarifyPage(task: task, onStageChanged: () => setState(() {}));
    } else if (task.stage == GtdStage.clarify) {
      page = OrganizePage(task: task, onStageChanged: () => setState(() {}));
    } else if (task.stage == GtdStage.organize) {
      page = ReflectPage(task: task, onStageChanged: () => setState(() {}));
    } else {
      return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => page))
        .then((_) => _afterAiPage(task));
  }

  /// Called when an AI session closes. A task that just reached Engage must
  /// have time blocked, so the scheduling step opens automatically.
  void _afterAiPage(Task task) {
    if (!mounted) return;
    setState(() {});
    if (task.needsSchedule) _scheduleTask(task);
  }

  /// Engage step: user picks date, time and duration, the app asks for
  /// confirmation, adds the event to the calendar, then marks the task done.
  Future<void> _scheduleTask(Task task) async {
    final result = await showModalBottomSheet<_TimeBlock>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      showDragHandle: true,
      builder: (_) => _BlockTimeSheet(taskTitle: task.title),
    );
    if (result == null || !mounted) return;

    final fmt = DateFormat('EEE, MMM d · h:mm a');
    final end = result.start.add(Duration(minutes: result.minutes));
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm time block'),
        content: Text(
          'Block ${fmt.format(result.start)} – ${DateFormat('h:mm a').format(end)} '
          '(${result.minutes} min) on your calendar for "${task.title}"?\n\n'
          'The task will be marked as done.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Change time')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirm')),
        ],
      ),
    );
    if (!mounted) return;
    if (confirmed != true) {
      _scheduleTask(task); // scheduling is required, so ask again
      return;
    }

    final details = [
      if (task.description.isNotEmpty) task.description,
      if (task.nextAction.isNotEmpty) 'Next action: ${task.nextAction}',
    ].join('\n');

    final launched = await Add2Calendar.addEvent2Cal(Event(
      title: task.title,
      description: details,
      startDate: result.start,
      endDate: end,
    ));
    if (!mounted) return;

    if (!launched) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Could not open the calendar. Please try again.')),
      );
      _scheduleTask(task);
      return;
    }

    // The calendar app is now in front. This dialog waits in the todo app
    // until the user comes back and says whether the event was saved.
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.event_available_outlined),
        title: const Text('Did you save the event?'),
        content: Text(
          'Confirm once "${task.title}" is saved in your calendar for '
          '${DateFormat('EEE, MMM d · h:mm a').format(result.start)}.\n\n'
          'The task will show this planned time and be marked done.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Not saved')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Yes, saved')),
        ],
      ),
    );
    if (!mounted) return;

    if (saved != true) {
      _scheduleTask(task); // nothing is recorded until the user confirms
      return;
    }

    setState(() {
      task.scheduledStart = result.start;
      task.scheduledMinutes = result.minutes;
      task.isDone = true;
    });
  }

  void _openCommentHistory(Task task) {
    final Widget page;
    if (task.stage == GtdStage.reflect ||
        task.stage == GtdStage.engage) {
      page = ReflectPage(task: task, onStageChanged: () => setState(() {}));
    } else if (task.stage == GtdStage.organize) {
      page = OrganizePage(task: task, onStageChanged: () => setState(() {}));
    } else {
      page = ClarifyPage(task: task, onStageChanged: () => setState(() {}));
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => page))
        .then((_) => setState(() {}));
  }

  void _showEditDialog(Task task) {
    final editController = TextEditingController(text: task.title);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Task'),
        content: TextField(
          controller: editController,
          autofocus: true,
          maxLength: 100,
          decoration: const InputDecoration(hintText: 'Task title'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final newTitle = editController.text.trim();
              if (newTitle.isNotEmpty) setState(() => task.title = newTitle);
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ).then((_) => editController.dispose());
  }

  int get _completedCount => _tasks.where((t) => t.isDone).length;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Day'),
      ),
      drawer: Drawer(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Text('My Day',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink)),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.key_outlined),
                title: const Text('AI API Key'),
                onTap: () {
                  Navigator.pop(context); // close the drawer first
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SettingsPage()));
                },
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Column(
              children: [
                _buildProgressBar(colorScheme),
                Expanded(child: _buildTaskList(colorScheme)),
              ],
            ),
          ),
          _buildInputArea(colorScheme),
        ],
      ),
    );
  }

  Widget _buildProgressBar(ColorScheme colorScheme) {
    if (_tasks.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$_completedCount of ${_tasks.length} completed',
                  style: TextStyle(color: colorScheme.onSurfaceVariant)),
              Text('${(_completedCount / _tasks.length * 100).round()}%',
                  style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.primary)),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: _completedCount / _tasks.length,
            borderRadius: BorderRadius.circular(4),
            minHeight: 6,
          ),
        ],
      ),
    );
  }

  Widget _buildTaskList(ColorScheme colorScheme) {
    if (!_loaded) return const Center(child: CircularProgressIndicator());
    if (_tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline, size: 64, color: colorScheme.outlineVariant),
            const SizedBox(height: 12),
            Text('No tasks yet. Add one below!',
                style: TextStyle(color: colorScheme.onSurfaceVariant)),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _tasks.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _buildTaskCard(_tasks[i], colorScheme),
    );
  }

  Widget _buildTaskCard(Task task, ColorScheme colorScheme) {
    final commentCount = task.allComments.length;

    return Dismissible(
      key: ValueKey(task),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: colorScheme.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete, color: colorScheme.onError),
      ),
      onDismissed: (_) => _deleteTask(task),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _toggleExpanded(task),
          child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title row
              Row(
                children: [
                  Checkbox(
                    value: task.isDone,
                    shape: const CircleBorder(),
                    activeColor: priorityColor(task.priority),
                    side: BorderSide(
                        color: priorityColor(task.priority), width: 2),
                    onChanged: (_) => task.needsSchedule
                        ? _scheduleTask(task)
                        : _toggleTask(task),
                  ),
                  Expanded(
                    child: Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 15,
                        decoration: task.isDone ? TextDecoration.lineThrough : null,
                        color: task.isDone ? colorScheme.onSurfaceVariant : colorScheme.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: () => _showEditDialog(task),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),

              // Planned time (set when the calendar is blocked in Engage)
              if (task.scheduledStart != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 12, 6),
                  child: Row(
                    children: [
                      Icon(Icons.event_available_outlined,
                          size: 14, color: colorScheme.primary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Planned: ${task.scheduledLabel}',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: colorScheme.primary),
                        ),
                      ),
                    ],
                  ),
                ),

              // Stage chip + timestamp + comment count
              Padding(
                padding: const EdgeInsets.only(left: 12, bottom: 4),
                child: Row(
                  children: [
                    // Stage chip — AI-actionable stages open AI page, others are read-only
                    GestureDetector(
                      onTap: task.needsSchedule
                          ? () => _scheduleTask(task)
                          : task.stage.isAiActionable
                              ? () => _openAiPage(task)
                              : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: task.stage.color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              task.needsSchedule
                                  ? Icons.event_available_outlined
                                  : task.stage.isAiActionable
                                      ? Icons.auto_awesome
                                      : task.stage.icon,
                              size: 13,
                              color: task.stage.color,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              task.needsSchedule
                                  ? 'Block time'
                                  : task.stage.isAiActionable
                                      ? task.stage.actionLabel
                                      : task.stage.label,
                              style: TextStyle(
                                  fontSize: 11,
                                  color: task.stage.color,
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      task.formattedDate,
                      style: TextStyle(fontSize: 11, color: colorScheme.onSurfaceVariant),
                    ),
                    const Spacer(),
                    if (commentCount > 0)
                      GestureDetector(
                        onTap: () => _openCommentHistory(task),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Row(
                            children: [
                              Icon(Icons.chat_bubble_outline,
                                  size: 13, color: colorScheme.onSurfaceVariant),
                              const SizedBox(width: 4),
                              Text('$commentCount',
                                  style: TextStyle(
                                      fontSize: 11, color: colorScheme.onSurfaceVariant)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Expandable details
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: _expanded.contains(task)
                    ? _buildTaskDetails(task, colorScheme)
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskDetails(Task task, ColorScheme colorScheme) {
    final hasDetails = task.description.isNotEmpty ||
        task.nextAction.isNotEmpty ||
        task.dependencies.isNotEmpty ||
        task.priority.isNotEmpty ||
        task.scheduledStart != null ||
        task.eisenhowerQuadrant != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 1),
          const SizedBox(height: 12),
          if (!hasDetails)
            Text(
              'No details yet. Use the stage chip to start the AI session.',
              style: TextStyle(
                  fontSize: 12, color: colorScheme.onSurfaceVariant),
            ),
          if (task.description.isNotEmpty)
            _detailRow(Icons.description_outlined, 'Description',
                task.description, colorScheme),
          if (task.nextAction.isNotEmpty)
            _detailRow(Icons.arrow_right_alt, 'Next Action',
                task.nextAction, colorScheme),
          if (task.dependencies.isNotEmpty)
            _detailRow(Icons.link_outlined, 'Dependencies',
                task.dependencies, colorScheme),
          if (task.priority.isNotEmpty)
            _detailRow(
                Icons.flag_outlined, 'Priority', task.priority, colorScheme),
          if (task.scheduledStart != null)
            _detailRow(
                Icons.event_available_outlined,
                'Scheduled',
                '${task.scheduledLabel} (${task.scheduledMinutes} min)',
                colorScheme),
          if (task.eisenhowerQuadrant != null)
            _eisenhowerBadge(task.eisenhowerQuadrant!),
        ],
      ),
    );
  }

  Widget _detailRow(
      IconData icon, String label, String value, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurfaceVariant)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _eisenhowerBadge(EisenhowerQuadrant q) {
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 3),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: q.color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: q.color.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(q.icon, size: 12, color: q.color),
            const SizedBox(width: 5),
            Text(
              q.label,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: q.color),
            ),
            const SizedBox(width: 5),
            Text(
              '— ${q.description}',
              style: TextStyle(fontSize: 11, color: q.color.withValues(alpha: 0.8)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea(ColorScheme colorScheme) {
    final atLimit = _tasks.length >= _maxTasks;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              onSubmitted: (_) => _addTask(),
              enabled: !atLimit,
              maxLength: 100,
              decoration: InputDecoration(
                hintText: atLimit ? 'Task limit reached' : 'Capture a new task…',
                counterText: '',
                filled: true,
                fillColor: AppColors.fill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: atLimit ? null : _addTask,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.all(14),
              shape: const CircleBorder(),
            ),
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Engage: time-blocking sheet
// ---------------------------------------------------------------------------

class _TimeBlock {
  final DateTime start;
  final int minutes;
  const _TimeBlock(this.start, this.minutes);
}

class _BlockTimeSheet extends StatefulWidget {
  final String taskTitle;
  const _BlockTimeSheet({required this.taskTitle});

  @override
  State<_BlockTimeSheet> createState() => _BlockTimeSheetState();
}

class _BlockTimeSheetState extends State<_BlockTimeSheet> {
  static const _durations = [15, 30, 45, 60, 90, 120];

  late DateTime _date;
  late TimeOfDay _time;
  int _minutes = 30;

  @override
  void initState() {
    super.initState();
    // Default to the next half-hour slot.
    final now = DateTime.now().add(const Duration(minutes: 30));
    final rounded = DateTime(
        now.year, now.month, now.day, now.hour, now.minute < 30 ? 30 : 0)
        .add(Duration(hours: now.minute < 30 ? 0 : 1));
    _date = DateTime(rounded.year, rounded.month, rounded.day);
    _time = TimeOfDay(hour: rounded.hour, minute: rounded.minute);
  }

  DateTime get _start =>
      DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);

  bool get _isValid => _start.isAfter(DateTime.now());

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(DateTime(today.year, today.month, today.day))
          ? today
          : _date,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked =
        await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final end = _start.add(Duration(minutes: _minutes));

    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('When will you do this?',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(widget.taskTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: colorScheme.onSurfaceVariant)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(DateFormat('EEE, MMM d').format(_date)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.access_time, size: 18),
                    label: Text(_time.format(context)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Duration',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurfaceVariant)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _durations
                  .map((m) => ChoiceChip(
                        label: Text(m < 60
                            ? '$m min'
                            : m % 60 == 0
                                ? '${m ~/ 60} h'
                                : '${m ~/ 60} h ${m % 60} min'),
                        selected: _minutes == m,
                        onSelected: (_) => setState(() => _minutes = m),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 12),
            Text(
              _isValid
                  ? '${DateFormat('EEE, MMM d · h:mm a').format(_start)} – '
                      '${DateFormat('h:mm a').format(end)}'
                  : 'Pick a time in the future.',
              style: TextStyle(
                  fontSize: 13,
                  color: _isValid
                      ? colorScheme.onSurface
                      : colorScheme.error),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Later'),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: _isValid
                      ? () => Navigator.pop(
                          context, _TimeBlock(_start, _minutes))
                      : null,
                  icon: const Icon(Icons.event_available_outlined),
                  label: const Text('Review'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
