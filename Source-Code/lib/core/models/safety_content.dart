import '../safety/safety_copy.dart';
import 'value_state.dart';

class ContentSource {
  const ContentSource({
    required this.name,
    required this.documentTitle,
    this.url,
    this.documentVersion,
  });

  final String name;
  final String documentTitle;
  final String? url;
  final String? documentVersion;

  factory ContentSource.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final title = json['documentTitle'];
    if (name is! String || name.trim().isEmpty) {
      throw const FormatException('Content source name is missing.');
    }
    if (title is! String || title.trim().isEmpty) {
      throw const FormatException('Content source documentTitle is missing.');
    }
    return ContentSource(
      name: name,
      documentTitle: title,
      url: json['url'] as String?,
      documentVersion: json['documentVersion'] as String?,
    );
  }
}

class EmergencyNumber {
  const EmergencyNumber({required this.label, required this.number});

  final String label;
  final String number;
}

class FirstAidStep {
  const FirstAidStep({required this.order, required this.title, required this.body});

  final int order;
  final String title;
  final String body;

  factory FirstAidStep.fromJson(Map<String, dynamic> json) {
    final order = json['order'];
    final title = json['title'];
    final body = json['body'];
    if (order is! int || title is! String || body is! String) {
      throw const FormatException('First-aid step is malformed.');
    }
    if (title.trim().isEmpty || body.trim().isEmpty) {
      throw const FormatException('First-aid step text is empty.');
    }
    return FirstAidStep(order: order, title: title, body: body);
  }
}

class SafetyGuideItem {
  const SafetyGuideItem({required this.id, required this.title, required this.body});

  final String id;
  final String title;
  final String body;

  factory SafetyGuideItem.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final body = json['body'];
    if (id is! String || title is! String || body is! String) {
      throw const FormatException('Safety guide item is malformed.');
    }
    return SafetyGuideItem(id: id, title: title, body: body);
  }
}

/// Versioned, bundled safety content. Loaded from local assets only.
class SafetyContentBundle {
  const SafetyContentBundle({
    required this.schemaVersion,
    required this.contentVersion,
    required this.source,
    required this.reviewDate,
    required this.reviewer,
    required this.emergencyIntro,
    required this.emergencyNumber,
    required this.emergencyNumberLabel,
    required this.firstAidSteps,
    required this.doNot,
    required this.disclaimer,
    required this.safetyGuide,
  });

  final String schemaVersion;
  final String contentVersion;
  final ContentSource source;
  final DateTime reviewDate;

  /// [Unknown] until a named reviewer records clinical sign-off.
  final ValueState<String> reviewer;
  final String emergencyIntro;
  final EmergencyNumber emergencyNumber;
  final String emergencyNumberLabel;
  final List<FirstAidStep> firstAidSteps;
  final List<String> doNot;
  final String disclaimer;
  final List<SafetyGuideItem> safetyGuide;

  factory SafetyContentBundle.fromJson(Map<String, dynamic> json) {
    if (json['schemaVersion'] != '1') {
      throw FormatException(
        'Unsupported safety content schema: ${json['schemaVersion']}.',
      );
    }
    final contentVersion = json['contentVersion'];
    final sourceJson = json['source'];
    final reviewDateRaw = json['reviewDate'];
    final emergencyJson = json['emergency'];
    final firstAidJson = json['firstAid'];
    final guideJson = json['safetyGuide'];

    if (contentVersion is! String ||
        sourceJson is! Map<String, dynamic> ||
        reviewDateRaw is! String ||
        emergencyJson is! Map<String, dynamic> ||
        firstAidJson is! Map<String, dynamic> ||
        guideJson is! List) {
      throw const FormatException('Safety content bundle is missing required fields.');
    }

    final reviewDate = DateTime.tryParse(reviewDateRaw);
    if (reviewDate == null) {
      throw const FormatException('Safety content reviewDate is invalid.');
    }

    final intro = emergencyJson['intro'];
    final number = emergencyJson['defaultNumber'];
    final numberLabel = emergencyJson['defaultNumberLabel'];
    if (intro is! String ||
        intro.trim().isEmpty ||
        number is! String ||
        !RegExp(r'^[0-9+]{3,15}$').hasMatch(number) ||
        numberLabel is! String ||
        numberLabel.trim().isEmpty) {
      throw const FormatException('Emergency settings are malformed.');
    }

    final stepsJson = firstAidJson['steps'];
    final doNotJson = firstAidJson['doNot'];
    final disclaimer = firstAidJson['disclaimer'];
    if (stepsJson is! List ||
        stepsJson.isEmpty ||
        doNotJson is! List ||
        disclaimer is! String) {
      throw const FormatException('First-aid content is malformed.');
    }

    final steps = stepsJson
        .map((e) => FirstAidStep.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final doNot = doNotJson.whereType<String>().toList();
    final guide = guideJson
        .map((e) => SafetyGuideItem.fromJson(e as Map<String, dynamic>))
        .toList();
    if (guide.isEmpty) {
      throw const FormatException('Safety guide is empty.');
    }

    final reviewerRaw = json['reviewer'];
    final reviewer = reviewerRaw is String && reviewerRaw.trim().isNotEmpty
        ? Known<String>(reviewerRaw)
        : Unknown<String>('not yet clinically reviewed');

    return SafetyContentBundle(
      schemaVersion: '1',
      contentVersion: contentVersion,
      source: ContentSource.fromJson(sourceJson),
      reviewDate: reviewDate,
      reviewer: reviewer,
      emergencyIntro: intro,
      emergencyNumber: EmergencyNumber(label: numberLabel, number: number),
      emergencyNumberLabel: numberLabel,
      firstAidSteps: steps,
      doNot: doNot,
      disclaimer: disclaimer,
      safetyGuide: guide,
    );
  }

  String get reviewerLabel => switch (reviewer) {
        Known<String>(:final value) => value,
        Unknown<String>() => 'not yet clinically reviewed',
        Unavailable<String>() => 'review status unavailable',
      };

  /// Safety copy shown in consent-free banners.
  String get reviewDateLabel {
    final d = reviewDate;
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }

  static const String defaultNotice = SafetyCopy.snakeWarning;
}
