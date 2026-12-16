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
  static const quadrant = AiTag('QUADRANT');
  static const target = AiTag('TARGET');
  static const all = [
    description,
    nextAction,
    dependencies,
    priority,
    quadrant,
    target,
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
  static ClarifyOutcome? parseClarify(String reply) {
    if (!_endsWith(reply, AiMarker.clarified)) return null;
    return ClarifyOutcome(description: _valueOf(reply, AiTag.description));
  }

  static OrganizeOutcome? parseOrganize(String reply) {
    if (!_endsWith(reply, AiMarker.organized)) return null;
    return OrganizeOutcome(
      nextAction: _valueOf(reply, AiTag.nextAction),
      dependencies: _valueOf(reply, AiTag.dependencies),
      priority: _valueOf(reply, AiTag.priority),
    );
  }

  /// Returns null until the reply is complete and valid, so an incomplete
  /// answer keeps the conversation going:
  /// - it must end with the reflected marker and name a known quadrant
  /// - Do and Schedule also need a target that is not in the past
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
    if (target == null && quadrant.movesToEngage) return null;
    return ReflectOutcome(
      quadrant: quadrant,
      target: target,
      targetHasTime: target != null && raw.contains(':'),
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
