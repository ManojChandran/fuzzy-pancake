import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/models/ai_outcomes.dart';
import 'package:hello_world/models/eisenhower_quadrant.dart';
import 'package:hello_world/services/ai_protocol.dart';

String reflectReply(String quadrant, {String? target, bool marker = true}) => [
  'Because of X.',
  '[QUADRANT]$quadrant[/QUADRANT]',
  if (quadrant == 'Delegate') ...['[DELEGATE_TO]Priya[/DELEGATE_TO]'],
  if (target != null) '[TARGET]$target[/TARGET]',
  if (marker) AiMarker.reflected.text,
].join('\n');

void main() {
  // "Today" for every Reflect test: Tue 3 Jun 2031, 10:00
  final now = DateTime(2031, 6, 3, 10, 0);

  group('parseReflect', () {
    test('Do with a date and time', () {
      final o = AiProtocol.parseReflect(
        reflectReply('Do', target: '2031-06-04T14:00'),
        now: now,
      )!;
      expect(o.quadrant, EisenhowerQuadrant.doNow);
      expect(o.target, DateTime(2031, 6, 4, 14, 0));
      expect(o.targetHasTime, isTrue);
    });

    test('Schedule with a date only has no time of day', () {
      final o = AiProtocol.parseReflect(
        reflectReply('Schedule', target: '2031-06-10'),
        now: now,
      )!;
      expect(o.quadrant, EisenhowerQuadrant.schedule);
      expect(o.target, DateTime(2031, 6, 10));
      expect(o.targetHasTime, isFalse);
    });

    test('a target earlier today is still valid', () {
      final o = AiProtocol.parseReflect(
        reflectReply('Do', target: '2031-06-03T08:00'),
        now: now,
      );
      expect(o, isNotNull);
    });

    test('Do or Schedule without a target is not complete', () {
      expect(AiProtocol.parseReflect(reflectReply('Do'), now: now), isNull);
      expect(
        AiProtocol.parseReflect(reflectReply('Schedule'), now: now),
        isNull,
      );
    });

    test('a target in the past is not accepted', () {
      expect(
        AiProtocol.parseReflect(
          reflectReply('Do', target: '2031-06-02'),
          now: now,
        ),
        isNull,
      );
    });

    test('an unreadable target is not accepted', () {
      expect(
        AiProtocol.parseReflect(
          reflectReply('Do', target: 'next friday'),
          now: now,
        ),
        isNull,
      );
    });

    test('Delegate may have a follow-up date but does not need one', () {
      final withDate = AiProtocol.parseReflect(
        reflectReply('Delegate', target: '2031-06-06'),
        now: now,
      )!;
      expect(withDate.target, DateTime(2031, 6, 6));
      final without = AiProtocol.parseReflect(
        reflectReply('Delegate'),
        now: now,
      )!;
      expect(without.target, isNull);
    });

    test('Eliminate ignores any target', () {
      final o = AiProtocol.parseReflect(
        reflectReply('Eliminate', target: '2031-06-06'),
        now: now,
      )!;
      expect(o.quadrant, EisenhowerQuadrant.eliminate);
      expect(o.target, isNull);
    });

    test('not complete without the marker or with an unknown quadrant', () {
      expect(
        AiProtocol.parseReflect(
          reflectReply('Do', target: '2031-06-04', marker: false),
          now: now,
        ),
        isNull,
      );
      expect(
        AiProtocol.parseReflect(
          reflectReply('Maybe', target: '2031-06-04'),
          now: now,
        ),
        isNull,
      );
    });
  });

  group('delegation', () {
    final now = DateTime(2031, 6, 3, 10);

    String reply(
      String quadrant, {
      String? to,
      String? contact,
      String? target = '2031-06-06',
    }) => [
      'Because of X.',
      '[QUADRANT]$quadrant[/QUADRANT]',
      if (to != null) '[DELEGATE_TO]$to[/DELEGATE_TO]',
      if (contact != null) '[DELEGATE_CONTACT]$contact[/DELEGATE_CONTACT]',
      if (target != null) '[TARGET]$target[/TARGET]',
      AiMarker.reflected.text,
    ].join('\n');

    ReflectOutcome? read(String text) =>
        AiProtocol.parseReflect(text, now: now);

    test('records the person, how to reach them and the date', () {
      final o = read(
        reply('Delegate', to: 'Priya', contact: 'priya@example.com'),
      )!;
      expect(o.delegateTo, 'Priya');
      expect(o.delegateContact, 'priya@example.com');
      expect(o.target, DateTime(2031, 6, 6));
    });

    test('the contact is optional', () {
      for (final contact in [null, 'None', ' ']) {
        final o = read(reply('Delegate', to: 'Priya', contact: contact))!;
        expect(o.delegateTo, 'Priya');
        expect(o.delegateContact, isEmpty);
      }
    });

    test('Do or Schedule can also be handed to someone', () {
      final o = read(reply('Schedule', to: 'Assistant', target: '2031-06-10'))!;
      expect(o.quadrant, EisenhowerQuadrant.schedule);
      expect(o.delegateTo, 'Assistant');
    });

    test('a task the user keeps has no delegation', () {
      for (final to in [null, 'None', 'none', '  ']) {
        final o = read(reply('Do', to: to, contact: 'x@y.z'))!;
        expect(o.delegateTo, isEmpty);
        expect(o.delegateContact, isEmpty);
      }
    });

    test('Delegate needs a person, even if not chosen yet', () {
      expect(read(reply('Delegate')), isNull);
      expect(read(reply('Delegate', to: 'None')), isNull);
      expect(
        read(reply('Delegate', to: 'Not chosen yet'))!.delegateTo,
        'Not chosen yet',
      );
    });

    test('naming a person needs nothing else: no readiness check', () {
      expect(read(reply('Delegate', to: 'Priya')), isNotNull);
    });

    test('Eliminate ignores delegation', () {
      final o = read(reply('Eliminate', to: 'Priya', target: null))!;
      expect(o.delegateTo, isEmpty);
    });

    test('names and contacts are capped, and the tags are hidden', () {
      final o = read(reply('Delegate', to: 'N' * 200, contact: 'c' * 300))!;
      expect(o.delegateTo.length, AiProtocol.maxPersonLength);
      expect(o.delegateContact.length, AiProtocol.maxContactLength);
      final shown = AiProtocol.displayText(
        reply('Delegate', to: 'Priya', contact: '555'),
      );
      expect(shown, 'Because of X.');
    });
  });

  group('completion marker position', () {
    test('a marker mentioned inside a sentence does not finish the stage', () {
      expect(
        AiProtocol.parseClarify("I won't add [CLARIFIED] until I know more."),
        isNull,
      );
    });

    test('a marker that is not on the last line does not finish the stage', () {
      expect(
        AiProtocol.parseClarify('[CLARIFIED]\nOne more question?'),
        isNull,
      );
    });

    test('a marker on the last line finishes it, trailing space or not', () {
      const desc = '[DESC]Call them.[/DESC]\n';
      expect(AiProtocol.parseClarify('${desc}Done.\n[CLARIFIED]'), isNotNull);
      expect(
        AiProtocol.parseClarify('${desc}Done.\n  [CLARIFIED]  \n\n'),
        isNotNull,
      );
    });

    test('a marker for a different stage does not finish this one', () {
      expect(AiProtocol.parseClarify('Done.\n[ORGANIZED]'), isNull);
      expect(AiProtocol.parseOrganize('Done.\n[CLARIFIED]'), isNull);
    });
  });

  group('parseClarify and parseOrganize', () {
    test('Clarify reads the description', () {
      final o = AiProtocol.parseClarify(
        '[DESC]Call the accountant.[/DESC]\nGreat!\n[CLARIFIED]',
      )!;
      expect(o.description, 'Call the accountant.');
    });

    test('Clarify does not finish without a description', () {
      expect(AiProtocol.parseClarify('Great!\n[CLARIFIED]'), isNull);
      expect(
        AiProtocol.parseClarify('[DESC]  [/DESC]\nGreat!\n[CLARIFIED]'),
        isNull,
      );
    });

    test('Organize reads next action, dependencies and priority', () {
      final o = AiProtocol.parseOrganize(
        '[NEXT_ACTION]Book a call[/NEXT_ACTION]\n'
        '[DEPENDENCIES]Invoice list[/DEPENDENCIES]\n'
        '[PRIORITY]High[/PRIORITY]\n'
        'All set.\n[ORGANIZED]',
      )!;
      expect(o.nextAction, 'Book a call');
      expect(o.dependencies, 'Invoice list');
      expect(o.priority, 'High');
    });
  });

  group('parseOrganize validation', () {
    String reply({
      String? next = 'Book a call',
      String? deps = 'None',
      String? priority = 'High',
    }) => [
      if (next != null) '[NEXT_ACTION]$next[/NEXT_ACTION]',
      if (deps != null) '[DEPENDENCIES]$deps[/DEPENDENCIES]',
      if (priority != null) '[PRIORITY]$priority[/PRIORITY]',
      'All set.',
      AiMarker.organized.text,
    ].join('\n');

    test('a missing next action or priority is not complete', () {
      expect(AiProtocol.parseOrganize(reply(next: null)), isNull);
      expect(AiProtocol.parseOrganize(reply(next: ' ')), isNull);
      expect(AiProtocol.parseOrganize(reply(priority: null)), isNull);
    });

    test('only High, Medium or Low count as a priority', () {
      expect(AiProtocol.parseOrganize(reply(priority: 'Urgent')), isNull);
      expect(AiProtocol.parseOrganize(reply(priority: 'P1')), isNull);
      for (final priority in AiProtocol.priorities) {
        expect(
          AiProtocol.parseOrganize(reply(priority: priority))!.priority,
          priority,
        );
      }
    });

    test('priority is read in any capitals and stored in a standard form', () {
      expect(
        AiProtocol.parseOrganize(reply(priority: ' high '))!.priority,
        'High',
      );
      expect(AiProtocol.parseOrganize(reply(priority: 'LOW'))!.priority, 'Low');
    });

    test('missing dependencies are recorded as None', () {
      expect(AiProtocol.parseOrganize(reply(deps: null))!.dependencies, 'None');
      expect(AiProtocol.parseOrganize(reply(deps: ''))!.dependencies, 'None');
    });
  });

  group('subtasks', () {
    String reply(String? subtasks) => [
      '[NEXT_ACTION]Book a call[/NEXT_ACTION]',
      '[PRIORITY]High[/PRIORITY]',
      if (subtasks != null) '[SUBTASKS]\n$subtasks\n[/SUBTASKS]',
      'All set.',
      AiMarker.organized.text,
    ].join('\n');

    List<String> read(String? subtasks) =>
        AiProtocol.parseOrganize(reply(subtasks))!.subtasks;

    test('one subtask per line, bullets and numbers removed', () {
      expect(read('- Find the number\n* Call them\n• Note the figures'), [
        'Find the number',
        'Call them',
        'Note the figures',
      ]);
      expect(read('1. First\n2) Second'), ['First', 'Second']);
    });

    test('a missing, empty or "None" breakdown is an empty list', () {
      expect(read(null), isEmpty);
      expect(read(''), isEmpty);
      expect(read('None'), isEmpty);
    });

    test('blank lines and repeats are dropped', () {
      expect(read('- A\n\n- a\n- B'), ['A', 'B']);
    });

    test('the list and each item are capped', () {
      final many = [for (var i = 1; i <= 12; i++) '- Step $i'].join('\n');
      expect(read(many), hasLength(AiProtocol.maxSubtasks));
      final long = 'x' * 300;
      expect(read('- $long').single.length, AiProtocol.maxSubtaskLength);
    });

    test('a breakdown is optional: the stage still finishes without one', () {
      expect(AiProtocol.parseOrganize(reply(null)), isNotNull);
    });

    test('the tag is hidden from the user', () {
      final text = AiProtocol.displayText(reply('- A\n- B'));
      expect(text, isNot(contains('SUBTASKS')));
      expect(text, isNot(contains('- A')));
    });
  });

  group('displayText', () {
    test('removes every tag and marker and trims', () {
      final text = AiProtocol.displayText(
        '[DESC]hidden[/DESC]\n'
        '[NEXT_ACTION]a[/NEXT_ACTION][DEPENDENCIES]b[/DEPENDENCIES]\n'
        '[PRIORITY]c[/PRIORITY][QUADRANT]Do[/QUADRANT]'
        '[TARGET]2031-01-01[/TARGET]\nShown.\n[REFLECTED]',
      );
      expect(text, 'Shown.');
    });

    test('leaves ordinary text and brackets alone', () {
      expect(AiProtocol.displayText('Pick [A] or [B].'), 'Pick [A] or [B].');
    });
  });

  group('neutralize', () {
    test('defuses tags and markers typed by the user', () {
      final text = AiProtocol.neutralize(
        'x [CLARIFIED] y [DESC]z[/DESC] [REFLECTED] [TARGET]',
      );
      expect(text, 'x (CLARIFIED) y (DESC)z(/DESC) (REFLECTED) (TARGET)');
    });

    test('a neutralized reply can no longer finish a stage', () {
      final text = AiProtocol.neutralize('[CLARIFIED]');
      expect(AiProtocol.parseClarify(text), isNull);
    });

    test('leaves everything else as it was', () {
      expect(
        AiProtocol.neutralize('Buy milk [today] (maybe)'),
        'Buy milk [today] (maybe)',
      );
    });
  });
}
