import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/models/ai_outcomes.dart';
import 'package:hello_world/models/eisenhower_quadrant.dart';
import 'package:hello_world/models/gtd_stage.dart';
import 'package:hello_world/models/task.dart';

const clarified = ClarifyOutcome(description: 'Call the accountant');
const organized = OrganizeOutcome(
  nextAction: 'Find the number',
  dependencies: 'None',
  priority: 'High',
);

ReflectOutcome reflected(EisenhowerQuadrant quadrant) => ReflectOutcome(
  quadrant: quadrant,
  target: DateTime(2031, 6, 4, 9),
  targetHasTime: true,
);

Task taskAt(GtdStage stage) {
  final task = Task(title: 'T');
  if (stage.isAtLeast(GtdStage.clarify)) task.markClarified(clarified);
  if (stage.isAtLeast(GtdStage.organize)) task.markOrganized(organized);
  if (stage == GtdStage.engage) {
    task.markReflected(reflected(EisenhowerQuadrant.doNow));
  }
  return task;
}

void main() {
  group('stages move one step forward', () {
    test('Capture to Clarify records the description', () {
      final task = Task(title: 'T');

      expect(task.markClarified(clarified), isTrue);

      expect(task.stage, GtdStage.clarify);
      expect(task.description, 'Call the accountant');
    });

    test('Clarify to Organize records next action, dependencies, priority', () {
      final task = taskAt(GtdStage.clarify);

      expect(task.markOrganized(organized), isTrue);

      expect(task.stage, GtdStage.organize);
      expect(task.nextAction, 'Find the number');
      expect(task.dependencies, 'None');
      expect(task.priority, 'High');
    });

    test('Organize keeps the agreed subtasks, and they survive saving', () {
      final task = taskAt(GtdStage.clarify);
      task.markOrganized(
        const OrganizeOutcome(
          nextAction: 'Find the number',
          dependencies: 'None',
          priority: 'High',
          subtasks: ['Find the number', 'Call them'],
        ),
      );
      expect(task.subtasks, ['Find the number', 'Call them']);
      expect(Task.fromJson(task.toJson()).subtasks, task.subtasks);
    });

    test('saved data without subtasks, or with junk, loads as none', () {
      expect(Task.fromJson({'title': 'Old'}).subtasks, isEmpty);
      expect(
        Task.fromJson({
          'title': 'Odd',
          'subtasks': ['ok', 3, null],
        }).subtasks,
        ['ok'],
      );
      expect(
        Task.fromJson({'title': 'Bad', 'subtasks': 'x'}).subtasks,
        isEmpty,
      );
    });

    test('a task handed to someone ends in Delegate, not Engage', () {
      for (final quadrant in EisenhowerQuadrant.values) {
        final task = taskAt(GtdStage.organize);
        task.markReflected(
          ReflectOutcome(
            quadrant: quadrant,
            target: null,
            targetHasTime: false,
            delegateTo: 'Priya',
          ),
        );
        expect(task.stage, GtdStage.delegate, reason: quadrant.label);
        expect(task.isDone, isFalse);
        expect(task.canComplete, isTrue);
      }
    });

    test('Engage is only for the user\'s own tasks', () {
      final task = taskAt(GtdStage.organize);
      task.markReflected(reflected(EisenhowerQuadrant.doNow));
      expect(task.stage, GtdStage.engage);
      expect(task.delegateTo, isEmpty);
    });

    test('a Delegate task cannot be moved on by a later answer', () {
      final task = taskAt(GtdStage.organize);
      task.markReflected(
        const ReflectOutcome(
          quadrant: EisenhowerQuadrant.delegate,
          target: null,
          targetHasTime: false,
          delegateTo: 'Priya',
        ),
      );
      expect(task.markReflected(reflected(EisenhowerQuadrant.doNow)), isFalse);
      expect(task.stage, GtdStage.delegate);
      expect(task.delegateTo, 'Priya');
    });

    test(
      'a handed-over task saved in Engage before this stage is Delegate',
      () {
        final task = Task.fromJson({
          'title': 'Old',
          'stage': 'engage',
          'delegateTo': 'Priya',
        });
        expect(task.stage, GtdStage.delegate);
        final own = Task.fromJson({'title': 'Mine', 'stage': 'engage'});
        expect(own.stage, GtdStage.engage);
      },
    );

    test('Reflect records who the task is handed to and how to reach them', () {
      final task = taskAt(GtdStage.organize);
      task.markReflected(
        ReflectOutcome(
          quadrant: EisenhowerQuadrant.delegate,
          target: DateTime(2031, 6, 6),
          targetHasTime: false,
          delegateTo: 'Priya',
          delegateContact: 'priya@example.com',
        ),
      );
      expect(task.delegateTo, 'Priya');
      final saved = Task.fromJson(task.toJson());
      expect(saved.delegateTo, 'Priya');
      expect(saved.delegateContact, 'priya@example.com');
    });

    test('older saved tasks load with no delegation', () {
      final task = Task.fromJson({'title': 'Old', 'stage': 'engage'});
      expect(task.delegateTo, isEmpty);
      expect(task.delegateContact, isEmpty);
    });

    for (final quadrant in EisenhowerQuadrant.values) {
      test('${quadrant.label} goes on to Engage and stays open', () {
        final task = taskAt(GtdStage.organize);
        expect(task.markReflected(reflected(quadrant)), isTrue);
        expect(task.stage, GtdStage.engage);
        expect(task.isDone, isFalse);
        expect(task.canComplete, isTrue);
      });
    }

    test('only an Engage task can be completed', () {
      for (final stage in [
        GtdStage.capture,
        GtdStage.clarify,
        GtdStage.organize,
      ]) {
        expect(taskAt(stage).canComplete, isFalse, reason: stage.label);
      }
      expect(taskAt(GtdStage.engage).canComplete, isTrue);
    });

    test('a task saved at Reflect by an older version counts as Engage', () {
      final task = Task.fromJson({'title': 'Old', 'stage': 'reflect'});
      expect(task.stage, GtdStage.engage);
    });
  });

  group('stages cannot be skipped', () {
    test('a Capture task cannot be organized or reflected', () {
      final task = Task(title: 'T');

      expect(task.markOrganized(organized), isFalse);
      expect(task.markReflected(reflected(EisenhowerQuadrant.doNow)), isFalse);

      expect(task.stage, GtdStage.capture);
      expect(task.priority, '');
      expect(task.eisenhowerQuadrant, isNull);
    });

    test('a Clarify task cannot be reflected', () {
      final task = taskAt(GtdStage.clarify);

      expect(task.markReflected(reflected(EisenhowerQuadrant.doNow)), isFalse);

      expect(task.stage, GtdStage.clarify);
    });
  });

  group('stages never go backwards', () {
    test('a later answer cannot move an Engage task back or mark it done', () {
      final task = taskAt(GtdStage.engage);

      expect(task.markClarified(clarified), isFalse);
      expect(task.markOrganized(organized), isFalse);
      expect(
        task.markReflected(reflected(EisenhowerQuadrant.eliminate)),
        isFalse,
      );

      expect(task.stage, GtdStage.engage);
      expect(task.isDone, isFalse);
      expect(task.eisenhowerQuadrant, EisenhowerQuadrant.doNow);
    });

    test('a refused change leaves every field as it was', () {
      final task = taskAt(GtdStage.organize);

      task.markClarified(const ClarifyOutcome(description: 'changed'));

      expect(task.description, 'Call the accountant');
    });
  });

  group('Task.targetLabel', () {
    String labelFor(DateTime t, {bool hasTime = false}) =>
        (Task(title: 'x')
              ..targetAt = t
              ..targetHasTime = hasTime)
            .targetLabel;

    test('is empty when no target is set', () {
      expect(Task(title: 'x').targetLabel, '');
    });

    test('says Today and Tomorrow', () {
      final n = DateTime.now();
      expect(labelFor(DateTime(n.year, n.month, n.day)), 'Today');
      expect(labelFor(DateTime(n.year, n.month, n.day + 1)), 'Tomorrow');
    });

    test('adds the time of day when one was given', () {
      final n = DateTime.now();
      expect(
        labelFor(DateTime(n.year, n.month, n.day, 14, 30), hasTime: true),
        'Today · 2:30 PM',
      );
    });
  });
}
