import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('empty storage loads as no tasks', () async {
    expect(await TaskStore.load(), isEmpty);
  });

  test('a fully populated task survives save and load', () async {
    final task = Task(title: 'Plan offsite')
      ..isDone = true
      ..stage = GtdStage.engage
      ..description = 'Book venue and invite team'
      ..nextAction = 'Email the venue'
      ..dependencies = 'Budget approval'
      ..priority = 'High'
      ..eisenhowerQuadrant = EisenhowerQuadrant.schedule
      ..targetAt = DateTime(2030, 6, 7, 14, 30)
      ..targetHasTime = true;
    task.clarifyComments
        .add(TaskComment(author: CommentAuthor.ai, text: 'What is the goal?'));
    task.clarifyComments
        .add(TaskComment(author: CommentAuthor.user, text: 'Team bonding'));
    task.reflectComments
        .add(TaskComment(author: CommentAuthor.ai, text: 'Placed in Schedule'));

    await TaskStore.save([task, Task(title: 'Second')..inToday = false]);
    final loaded = await TaskStore.load();

    expect(loaded.map((t) => t.title), ['Plan offsite', 'Second']);
    final t = loaded.first;
    expect(t.isDone, isTrue);
    expect(t.stage, GtdStage.engage);
    expect(t.description, 'Book venue and invite team');
    expect(t.nextAction, 'Email the venue');
    expect(t.dependencies, 'Budget approval');
    expect(t.priority, 'High');
    expect(t.eisenhowerQuadrant, EisenhowerQuadrant.schedule);
    expect(t.targetAt, DateTime(2030, 6, 7, 14, 30));
    expect(t.targetHasTime, isTrue);
    expect(t.createdAt, task.createdAt);
    expect(t.clarifyComments.map((c) => c.text),
        ['What is the goal?', 'Team bonding']);
    expect(t.clarifyComments.last.author, CommentAuthor.user);
    expect(t.organizeComments, isEmpty);
    expect(t.reflectComments.single.text, 'Placed in Schedule');
    expect(loaded.last.stage, GtdStage.capture);
    expect(t.inToday, isTrue);
    expect(loaded.last.inToday, isFalse);
    expect(loaded.last.eisenhowerQuadrant, isNull);
    expect(loaded.last.targetAt, isNull);
    expect(loaded.last.targetHasTime, isFalse);
  });

  test('corrupt data loads as empty and is kept aside, not lost', () async {
    SharedPreferences.setMockInitialValues({'tasks_v1': '{not valid json'});

    expect(await TaskStore.load(), isEmpty);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('tasks_v1_corrupt'), '{not valid json');
  });

  test('unknown or missing fields fall back to safe defaults', () async {
    SharedPreferences.setMockInitialValues({
      'tasks_v1': '[{"title":"Old","stage":"nonsense"}]',
    });

    final loaded = await TaskStore.load();

    expect(loaded.single.title, 'Old');
    expect(loaded.single.stage, GtdStage.capture);
    expect(loaded.single.isDone, isFalse);
    expect(loaded.single.inToday, isTrue); // saved before tabs existed
  });

  test('data saved with the removed schedule fields still loads', () async {
    SharedPreferences.setMockInitialValues({
      'tasks_v1': '[{"title":"Legacy","stage":"engage","isDone":true,'
          '"scheduledStart":"2030-06-03T14:00:00.000","scheduledMinutes":45}]',
    });

    final loaded = await TaskStore.load();

    expect(loaded.single.title, 'Legacy');
    expect(loaded.single.stage, GtdStage.engage);
    expect(loaded.single.isDone, isTrue);
  });
}
