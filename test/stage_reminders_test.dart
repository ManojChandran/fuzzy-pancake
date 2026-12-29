import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/models/ai_outcomes.dart';
import 'package:hello_world/models/eisenhower_quadrant.dart';
import 'package:hello_world/models/gtd_stage.dart';
import 'package:hello_world/models/task.dart';
import 'package:hello_world/models/task_comment.dart';
import 'package:hello_world/pages/todo_page.dart';
import 'package:hello_world/services/ai_coach.dart';
import 'package:hello_world/services/chat_model.dart';
import 'package:hello_world/services/stage_reminders.dart';
import 'package:hello_world/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeBackend implements ReminderBackend {
  final scheduled = <ReminderRequest>[];
  final cancelled = <int>[];
  final tapController = StreamController<String>.broadcast();
  String? launch;

  @override
  Future<void> schedule(ReminderRequest request) async =>
      scheduled.add(request);

  @override
  Future<void> cancel(int id) async => cancelled.add(id);

  @override
  Stream<String> get taps => tapController.stream;

  @override
  Future<String?> launchPayload() async => launch;
}

class SilentModel implements ChatModel {
  @override
  Future<String> reply({
    required String systemPrompt,
    required List<TaskComment> history,
    required String firstMessage,
  }) async => 'First question?';
}

final _start = DateTime(2031, 6, 3, 10, 0);

/// A task in [stage]. [n] makes the creation time, and so the notification
/// id, different from other tasks.
Task taskAt(GtdStage stage, {String title = 'Plan trip', int n = 0}) {
  final created = _start.add(Duration(seconds: n));
  final task = Task(title: title, createdAt: created);
  if (stage.index >= GtdStage.clarify.index) {
    task.markClarified(const ClarifyOutcome(description: 'd'));
  }
  if (stage.index >= GtdStage.organize.index) {
    task.markOrganized(
      const OrganizeOutcome(
        nextAction: 'n',
        dependencies: 'None',
        priority: 'High',
      ),
    );
  }
  if (stage == GtdStage.engage) {
    task.markReflected(
      const ReflectOutcome(
        quadrant: EisenhowerQuadrant.doNow,
        target: null,
        targetHasTime: false,
      ),
    );
  }
  task.stageChangedAt = created;
  return task;
}

void main() {
  late FakeBackend backend;
  late DateTime now;
  late StageReminders reminders;

  setUp(() {
    backend = FakeBackend();
    now = _start.add(const Duration(minutes: 1));
    reminders = StageReminders(backend, clock: () => now);
  });

  group('Task timing', () {
    test('a new task entered its stage when it was created', () {
      final task = Task(title: 'T', createdAt: _start);
      expect(task.stageChangedAt, _start);
      expect(task.nudgeAt, _start.add(const Duration(minutes: 30)));
    });

    test('moving to the next stage restarts the clock', () {
      final task = Task(title: 'T', createdAt: _start);
      final before = DateTime.now();
      task.markClarified(const ClarifyOutcome(description: 'd'));
      expect(task.stageChangedAt.isBefore(before), isFalse);
    });

    test('the time is saved, and older data falls back to creation time', () {
      final task = taskAt(GtdStage.clarify)
        ..stageChangedAt = DateTime(2031, 6, 3, 11);
      expect(
        Task.fromJson(task.toJson()).stageChangedAt,
        DateTime(2031, 6, 3, 11),
      );
      final old = Task.fromJson({
        'title': 'Old',
        'createdAt': _start.toIso8601String(),
      });
      expect(old.stageChangedAt, _start);
    });

    test('only tasks the AI can still move forward await a next step', () {
      expect(taskAt(GtdStage.capture).awaitsNextStep, isTrue);
      expect(taskAt(GtdStage.clarify).awaitsNextStep, isTrue);
      expect(taskAt(GtdStage.organize).awaitsNextStep, isTrue);
      expect(taskAt(GtdStage.engage).awaitsNextStep, isFalse);
      expect((taskAt(GtdStage.capture)..isDone = true).awaitsNextStep, isFalse);
    });
  });

  group('StageReminders', () {
    test(
      'schedules a nudge 30 minutes after the task entered its stage',
      () async {
        final task = taskAt(GtdStage.capture);
        await reminders.sync([task]);
        final request = backend.scheduled.single;
        expect(request.at, _start.add(const Duration(minutes: 30)));
        expect(request.title, '"Plan trip" is waiting');
        expect(request.body, contains('Capture'));
        expect(request.body, contains('clarify it with the AI'));
        expect(request.payload, reminderPayload(task));
      },
    );

    test('the text names the next step for each stage', () async {
      final clarify = taskAt(GtdStage.clarify, title: 'B', n: 1);
      final organize = taskAt(GtdStage.organize, title: 'C', n: 2);
      await reminders.sync([clarify, organize]);
      final bodies = backend.scheduled.map((r) => r.body).toList();
      expect(bodies[0], contains('organize it with the AI'));
      expect(bodies[1], contains('reflect on it with the AI'));
    });

    test('Engage and finished tasks get no nudge', () async {
      await reminders.sync([
        taskAt(GtdStage.engage, n: 1),
        taskAt(GtdStage.capture, n: 2)..isDone = true,
      ]);
      expect(backend.scheduled, isEmpty);
    });

    test(
      'a Delegate task gets no nudge: there is no next step for the AI',
      () async {
        final task = taskAt(GtdStage.organize, n: 1)
          ..markReflected(
            const ReflectOutcome(
              quadrant: EisenhowerQuadrant.delegate,
              target: null,
              targetHasTime: false,
              delegateTo: 'Priya',
            ),
          );
        expect(task.stage, GtdStage.delegate);
        await reminders.sync([task]);
        expect(backend.scheduled, isEmpty);
      },
    );

    test('syncing again with nothing changed does nothing', () async {
      final task = taskAt(GtdStage.capture);
      await reminders.sync([task]);
      await reminders.sync([task]);
      expect(backend.scheduled, hasLength(1));
    });

    test(
      'a new stage replaces the old nudge with a fresh 30 minutes',
      () async {
        final task = taskAt(GtdStage.capture);
        await reminders.sync([task]);
        task
          ..markClarified(const ClarifyOutcome(description: 'd'))
          ..stageChangedAt = _start.add(const Duration(minutes: 20));
        now = _start.add(const Duration(minutes: 20));
        await reminders.sync([task]);
        expect(backend.cancelled, contains(reminderIdFor(task)));
        expect(
          backend.scheduled.last.at,
          _start.add(const Duration(minutes: 50)),
        );
        expect(backend.scheduled.last.body, contains('Clarify'));
      },
    );

    test(
      'the nudge is cancelled at Engage and when the task is deleted',
      () async {
        final reached = taskAt(GtdStage.organize, title: 'A', n: 1);
        final deleted = taskAt(GtdStage.capture, title: 'B', n: 2);
        await reminders.sync([reached, deleted]);
        expect(backend.cancelled, isEmpty);
        reached.markReflected(
          const ReflectOutcome(
            quadrant: EisenhowerQuadrant.doNow,
            target: null,
            targetHasTime: false,
          ),
        );
        await reminders.sync([reached]);
        expect(
          backend.cancelled,
          containsAll([reminderIdFor(reached), reminderIdFor(deleted)]),
        );
      },
    );

    test(
      'a nudge that already fired is not cancelled when time passes',
      () async {
        final task = taskAt(GtdStage.capture);
        await reminders.sync([task]);
        now = _start.add(const Duration(minutes: 45));
        await reminders.sync([task]);
        expect(backend.cancelled, isEmpty);
      },
    );

    test('a task already past its time on first sight is left alone', () async {
      now = _start.add(const Duration(hours: 5));
      await reminders.sync([taskAt(GtdStage.capture)]);
      expect(backend.scheduled, isEmpty);
    });

    test(
      'an overdue task\'s notification is dismissed when it is deleted',
      () async {
        now = _start.add(const Duration(hours: 5));
        final task = taskAt(GtdStage.capture);
        await reminders.sync([task]);
        expect(backend.scheduled, isEmpty);
        await reminders.sync([]);
        expect(backend.cancelled, [reminderIdFor(task)]);
      },
    );

    test('the first sync clears leftovers of tasks that moved on', () async {
      final done = taskAt(GtdStage.engage);
      await reminders.sync([done]);
      expect(backend.cancelled, [reminderIdFor(done)]);
    });
  });

  group('tapping a reminder', () {
    Future<FakeBackend> pump(WidgetTester tester, {String? launch}) async {
      final fake = FakeBackend()..launch = launch;
      SharedPreferences.setMockInitialValues({
        'tasks_v1':
            '[{"title":"Plan trip","stage":"capture",'
            '"createdAt":"${_start.toIso8601String()}"}]',
      });
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: TodoPage(
            coach: AiCoach(SilentModel()),
            reminders: StageReminders(fake),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return fake;
    }

    testWidgets('opens the AI step the task is waiting for', (tester) async {
      final fake = await pump(tester);
      fake.tapController.add(_start.toIso8601String());
      await tester.pumpAndSettle();
      expect(find.text('Clarify Task'), findsOneWidget);
      expect(find.text('First question?'), findsOneWidget);
    });

    testWidgets('a notification that started the app opens it too', (
      tester,
    ) async {
      await pump(tester, launch: _start.toIso8601String());
      expect(find.text('Clarify Task'), findsOneWidget);
    });

    testWidgets('a tap for a task that no longer exists does nothing', (
      tester,
    ) async {
      final fake = await pump(tester);
      fake.tapController.add('2000-01-01T00:00:00.000');
      await tester.pumpAndSettle();
      expect(find.text('Clarify Task'), findsNothing);
    });

    testWidgets('the app schedules a nudge for a task it loads', (
      tester,
    ) async {
      final fake = await pump(tester);
      // The task is dated 2031, so its nudge is still in the future.
      expect(fake.scheduled, hasLength(1));
    });
  });
}
