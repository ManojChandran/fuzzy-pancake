import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/main.dart';

void main() {
  // "Today" for every test: Tue 3 Jun 2031, 10:00
  final now = DateTime(2031, 6, 3, 10, 0);

  String reply(String quadrant, {String? target, bool reflected = true}) =>
      'Because of X. '
      '[QUADRANT]$quadrant[/QUADRANT]'
      '${target == null ? '' : '[TARGET]$target[/TARGET]'}'
      '${reflected ? '[REFLECTED]' : ''}';

  group('parseReflectOutcome', () {
    test('Do with a date and time', () {
      final o = parseReflectOutcome(
          reply('Do', target: '2031-06-04T14:00'), now: now)!;
      expect(o.quadrant, EisenhowerQuadrant.doNow);
      expect(o.target, DateTime(2031, 6, 4, 14, 0));
      expect(o.targetHasTime, isTrue);
    });

    test('Schedule with a date only has no time of day', () {
      final o = parseReflectOutcome(
          reply('Schedule', target: '2031-06-10'), now: now)!;
      expect(o.quadrant, EisenhowerQuadrant.schedule);
      expect(o.target, DateTime(2031, 6, 10));
      expect(o.targetHasTime, isFalse);
    });

    test('a target earlier today is still valid', () {
      final o = parseReflectOutcome(
          reply('Do', target: '2031-06-03T08:00'), now: now);
      expect(o, isNotNull);
    });

    test('Do or Schedule without a target is not complete', () {
      expect(parseReflectOutcome(reply('Do'), now: now), isNull);
      expect(parseReflectOutcome(reply('Schedule'), now: now), isNull);
    });

    test('a target in the past is not accepted', () {
      expect(
          parseReflectOutcome(reply('Do', target: '2031-06-02'), now: now),
          isNull);
    });

    test('an unreadable target is not accepted', () {
      expect(
          parseReflectOutcome(reply('Do', target: 'next friday'), now: now),
          isNull);
    });

    test('Delegate may have a follow-up date but does not need one', () {
      final withDate = parseReflectOutcome(
          reply('Delegate', target: '2031-06-06'), now: now)!;
      expect(withDate.target, DateTime(2031, 6, 6));
      final without = parseReflectOutcome(reply('Delegate'), now: now)!;
      expect(without.target, isNull);
    });

    test('Eliminate ignores any target', () {
      final o = parseReflectOutcome(
          reply('Eliminate', target: '2031-06-06'), now: now)!;
      expect(o.quadrant, EisenhowerQuadrant.eliminate);
      expect(o.target, isNull);
    });

    test('not complete without [REFLECTED] or with an unknown quadrant', () {
      expect(
          parseReflectOutcome(
              reply('Do', target: '2031-06-04', reflected: false),
              now: now),
          isNull);
      expect(
          parseReflectOutcome(reply('Maybe', target: '2031-06-04'), now: now),
          isNull);
    });
  });

  group('Task.targetLabel', () {
    String labelFor(DateTime t, {bool hasTime = false}) => (Task(title: 'x')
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
      expect(labelFor(DateTime(n.year, n.month, n.day, 14, 30), hasTime: true),
          'Today · 2:30 PM');
    });
  });
}
