import '../models/ai_outcomes.dart';
import '../models/eisenhower_quadrant.dart';

/// A bracketed tag, such as `[DESC]…[/DESC]`, that carries one value in an
/// AI reply.
class AiTag {
  const AiTag(this.name);

  static const description = AiTag('DESC');
  static const nextAction = AiTag('NEXT_ACTION');
  static const dependencies = AiTag('DEPENDENCIES');
  static const priority = AiTag('PRIORITY');
  static const subtasks = AiTag('SUBTASKS');
  static const quadrant = AiTag('QUADRANT');
  static const target = AiTag('TARGET');
  static const delegateTo = AiTag('DELEGATE_TO');
  static const delegateContact = AiTag('DELEGATE_CONTACT');
  static const all = [
    description,
    nextAction,
    dependencies,
    priority,
    subtasks,
    quadrant,
    target,
    delegateTo,
    delegateContact,
  ];

  final String name;

  String get open => '[$name]';
  String get close => '[/$name]';
}

/// A marker the AI puts alone on the last line of its reply when a stage is
/// finished.
class AiMarker {
  const AiMarker(this.text);

  static const clarified = AiMarker('[CLARIFIED]');
  static const organized = AiMarker('[ORGANIZED]');
  static const reflected = AiMarker('[REFLECTED]');
  static const all = [clarified, organized, reflected];

  final String text;
}

/// Reads and cleans the structured parts of AI replies.
///
/// A stage only counts as finished when its marker is the last line of the
/// reply. A marker that is merely mentioned in a sentence does not count.
abstract final class AiProtocol {
  /// Null until the reply ends with the marker and has a description, so a
  /// stage is never finished with nothing recorded.
  static ClarifyOutcome? parseClarify(String reply) {
    if (!_endsWith(reply, AiMarker.clarified)) return null;
    final description = _valueOf(reply, AiTag.description);
    if (description.isEmpty) return null;
    return ClarifyOutcome(description: description);
  }

  /// Null until the reply ends with the marker, names a next action and gives
  /// a priority of High, Medium or Low (any capitals). Missing dependencies
  /// are recorded as "None". Subtasks are optional.
  static OrganizeOutcome? parseOrganize(String reply) {
    if (!_endsWith(reply, AiMarker.organized)) return null;
    final nextAction = _valueOf(reply, AiTag.nextAction);
    final priority = _priorityFrom(_valueOf(reply, AiTag.priority));
    if (nextAction.isEmpty || priority == null) return null;
    final dependencies = _valueOf(reply, AiTag.dependencies);
    return OrganizeOutcome(
      nextAction: nextAction,
      dependencies: dependencies.isEmpty ? 'None' : dependencies,
      priority: priority,
      subtasks: _subtasksFrom(_valueOf(reply, AiTag.subtasks)),
    );
  }

  /// Most subtasks kept from one reply, and the longest one.
  static const maxSubtasks = 8;
  static const maxSubtaskLength = 120;

  /// One subtask per line. Bullets and numbers the AI adds are dropped, as are
  /// blank lines, repeats and a lone "None"; the rest is capped in number and
  /// length.
  static List<String> _subtasksFrom(String raw) {
    final seen = <String>{};
    final result = <String>[];
    for (final line in raw.split('\n')) {
      var text = line
          .replaceFirst(RegExp(r'^\s*(?:[-*•]|\d+[.)])\s*'), '')
          .trim();
      if (text.length > maxSubtaskLength) {
        text = text.substring(0, maxSubtaskLength).trimRight();
      }
      if (text.isEmpty || text.toLowerCase() == 'none') continue;
      if (seen.add(text.toLowerCase())) result.add(text);
      if (result.length == maxSubtasks) break;
    }
    return result;
  }

  /// Returns null until the reply is complete and valid, so an incomplete
  /// answer keeps the conversation going:
  /// - it must end with the reflected marker and name a known quadrant
  /// - Do and Schedule also need a target that is not in the past
  /// - Delegate needs a person (or "Not chosen yet")
  static ReflectOutcome? parseReflect(String reply, {DateTime? now}) {
    if (!_endsWith(reply, AiMarker.reflected)) return null;
    final quadrant = _quadrantFrom(_valueOf(reply, AiTag.quadrant));
    if (quadrant == null) return null;
    if (quadrant == EisenhowerQuadrant.eliminate) {
      return ReflectOutcome(
        quadrant: quadrant,
        target: null,
        targetHasTime: false,
      );
    }
    final raw = _valueOf(reply, AiTag.target);
    final target = _futureDate(raw, now ?? DateTime.now());
    if (target == null && quadrant.needsTarget) return null;
    final delegateTo = _personFrom(_valueOf(reply, AiTag.delegateTo));
    final contact = delegateTo.isEmpty
        ? ''
        : _personFrom(_valueOf(reply, AiTag.delegateContact), maxContactLength);
    if (quadrant == EisenhowerQuadrant.delegate && delegateTo.isEmpty) {
      return null;
    }
    return ReflectOutcome(
      quadrant: quadrant,
      target: target,
      targetHasTime: target != null && raw.contains(':'),
      delegateTo: delegateTo,
      delegateContact: contact,
    );
  }

  /// The reply as the user should see it, without tags or markers.
  static String displayText(String reply) {
    var text = reply;
    for (final tag in AiTag.all) {
      text = text.replaceAll(_tagPattern(tag), '');
    }
    for (final marker in AiMarker.all) {
      text = text.replaceAll(marker.text, '');
    }
    return text.trim();
  }

  /// Defuses protocol tokens in text that came from the user, so it cannot
  /// pose as the AI's own tags or markers.
  static String neutralize(String text) {
    final tokens = [
      for (final tag in AiTag.all) ...[tag.open, tag.close],
      for (final marker in AiMarker.all) marker.text,
    ];
    var result = text;
    for (final token in tokens) {
      result = result.replaceAll(token, _withParentheses(token));
    }
    return result;
  }

  static bool _endsWith(String reply, AiMarker marker) =>
      reply.trim().split('\n').last.trim() == marker.text;

  static String _valueOf(String reply, AiTag tag) =>
      _tagPattern(tag).firstMatch(reply)?.group(1)?.trim() ?? '';

  static RegExp _tagPattern(AiTag tag) => RegExp(
    '${RegExp.escape(tag.open)}(.*?)${RegExp.escape(tag.close)}',
    dotAll: true,
  );

  static String _withParentheses(String token) =>
      token.replaceAll('[', '(').replaceAll(']', ')');

  static const priorities = ['High', 'Medium', 'Low'];

  static const maxPersonLength = 60;
  static const maxContactLength = 100;

  /// A short text (a name or a contact), or empty for "None" and a missing
  /// tag.
  static String _personFrom(String raw, [int max = maxPersonLength]) {
    final text = raw.trim();
    if (text.isEmpty || text.toLowerCase() == 'none') return '';
    return text.length > max ? text.substring(0, max).trimRight() : text;
  }

  static String? _priorityFrom(String raw) {
    final wanted = raw.trim().toLowerCase();
    for (final priority in priorities) {
      if (priority.toLowerCase() == wanted) return priority;
    }
    return null;
  }

  static EisenhowerQuadrant? _quadrantFrom(String name) {
    final wanted = name.toLowerCase();
    for (final quadrant in EisenhowerQuadrant.values) {
      if (quadrant.label.toLowerCase() == wanted) return quadrant;
    }
    return null;
  }

  static DateTime? _futureDate(String raw, DateTime now) {
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return null;
    final today = DateTime(now.year, now.month, now.day);
    return parsed.isBefore(today) ? null : parsed;
  }
}
