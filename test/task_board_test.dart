import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/models/task.dart';
import 'package:hello_world/models/task_board.dart';

/// A board with [done] finished and [open] unfinished tasks in Today, and
/// [scheduled] tasks waiting in Scheduled. Finished tasks are added first so
/// a full Today never pushes them out to Scheduled.
TaskBoard boardWith({int open = 0, int done = 0, int scheduled = 0}) {
  Task engaged(String title) =>
      Task.fromJson({'title': title, 'stage': 'engage'});
  return TaskBoard([
    for (var i = 0; i < done; i++) engaged('Done $i')..isDone = true,
    for (var i = 0; i < open; i++) engaged('Open $i'),
    for (var i = 0; i < scheduled; i++) engaged('Later $i')..inToday = false,
  ]);
}

void main() {
  group('where a new task goes', () {
    test('into Today while there is room', () {
      final board = boardWith(open: maxTodayTasks - 1);

      expect(board.add('Last one').inToday, isTrue);
    });

    test('into Scheduled once Today holds the maximum of open tasks', () {
      final board = boardWith(open: maxTodayTasks);

      expect(board.add('Overflow').inToday, isFalse);
      expect(board.scheduled.map((t) => t.title), ['Overflow']);
    });

    test('completed tasks do not take a slot', () {
      final board = boardWith(open: maxTodayTasks - 1, done: 5);

      expect(board.hasTodaySlot, isTrue);
      expect(board.freeTodaySlots, 1);
    });

    test('Scheduled tasks do not take a slot either', () {
      final board = boardWith(open: 3, scheduled: 4);

      expect(board.freeTodaySlots, maxTodayTasks - 3);
    });
  });

  group('moving a task to Today', () {
    test('works when a slot is free', () {
      final board = boardWith(open: 2, scheduled: 1);
      final task = board.scheduled.single;

      expect(board.moveToToday(task), isTrue);
      expect(task.inToday, isTrue);
    });

    test('is refused when Today is full', () {
      final board = boardWith(open: maxTodayTasks, scheduled: 1);
      final task = board.scheduled.single;

      expect(board.moveToToday(task), isFalse);
      expect(task.inToday, isFalse);
    });

    test('is refused for a task that is already in Today', () {
      final board = boardWith(open: 1);

      expect(board.moveToToday(board.today.single), isFalse);
    });

    test('works again once a Today task is completed', () {
      final board = boardWith(open: maxTodayTasks, scheduled: 1);
      final waiting = board.scheduled.single;

      board.toggleDone(board.today.first);

      expect(board.moveToToday(waiting), isTrue);
    });
  });

  group('completing and re-opening', () {
    test('a task can be completed even when Today is full', () {
      final board = boardWith(open: maxTodayTasks);

      expect(board.toggleDone(board.today.first), isTrue);
    });

    test('a finished Today task cannot be re-opened when Today is full', () {
      final board = boardWith(open: maxTodayTasks, done: 1);
      final finished = board.today.firstWhere((t) => t.isDone);

      expect(board.canToggleDone(finished), isFalse);
      expect(board.toggleDone(finished), isFalse);
      expect(finished.isDone, isTrue);
    });

    test('a Delegate task can be completed, like an Engage task', () {
      final delegated = Task.fromJson({
        'title': 'Handed over',
        'stage': 'engage',
        'delegateTo': 'Priya',
      });
      final board = TaskBoard([delegated]);
      expect(board.blockerFor(delegated), isNull);
      expect(board.toggleDone(delegated), isTrue);
      expect(delegated.isDone, isTrue);
    });

    test('a task that has not reached Engage cannot be completed', () {
      final board = TaskBoard([Task(title: 'Fresh')]);
      final task = board.today.single;
      expect(board.blockerFor(task), DoneBlock.stageNotReached);
      expect(board.toggleDone(task), isFalse);
      expect(task.isDone, isFalse);
    });

    test('a finished Scheduled task can always be re-opened', () {
      final board = boardWith(open: maxTodayTasks, scheduled: 1);
      final later = board.scheduled.single..isDone = true;

      expect(board.toggleDone(later), isTrue);
      expect(later.isDone, isFalse);
    });
  });

  test('remove and replaceAll change the list', () {
    final board = boardWith(open: 2);
    final Task gone = board.all.first;

    board.remove(gone);
    expect(board.all, hasLength(1));

    board.replaceAll([Task(title: 'A'), Task(title: 'B')]);
    expect(board.all.map((t) => t.title), ['A', 'B']);
  });
}
