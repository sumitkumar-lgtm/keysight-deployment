import 'package:flutter/material.dart';

class CampaignRequest {
  CampaignRequest({
    this.draftId,
    this.fiscalYear,
    this.tactics,
    this.topic,
    this.primaryCampaign,
    this.parentProgramDescriptor,
    this.programFamily,
    this.programImplementation,
    this.audience,
    this.marcomLead,
    this.mimUser,
    this.prevTactics,
    this.parentSubTactics,
  });

  final String? draftId;
  final String? fiscalYear;
  final List<TacticInfo>? tactics;
  final String? topic;
  final String? primaryCampaign;
  final String? parentProgramDescriptor;
  final String? programFamily;
  final String? programImplementation;
  final String? audience;
  final String? marcomLead;
  final String? mimUser;
  final String? prevTactics;
  final List<String>? parentSubTactics;

  CampaignRequest copyWith({
    final String? draftId,
    final String? fiscalYear,
    final List<TacticInfo>? tactics,
    final String? campaignSummary,
    final String? topic,
    final String? primaryCampaign,
    final String? parentProgramDescriptor,
    final String? programFamily,
    final String? programImplementation,
    final String? audience,
    final String? marcomLead,
    final String? mimUser,
    final String? prevTactics,
    final List<String>? parentSubTactics,
  }) {
    return CampaignRequest(
      draftId: draftId ?? this.draftId,
      fiscalYear: fiscalYear ?? this.fiscalYear,
      tactics: tactics ?? this.tactics,
      topic: topic ?? this.topic,
      primaryCampaign: primaryCampaign ?? this.primaryCampaign,
      parentProgramDescriptor:
          parentProgramDescriptor ?? this.parentProgramDescriptor,
      programFamily: programFamily ?? this.programFamily,
      programImplementation:
          programImplementation ?? this.programImplementation,
      audience: audience ?? this.audience,
      marcomLead: marcomLead ?? this.marcomLead,
      mimUser: mimUser ?? this.mimUser,
      prevTactics: prevTactics ?? this.prevTactics,
      parentSubTactics: parentSubTactics ?? this.parentSubTactics,
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      if (draftId != null) 'draftId': draftId,
      'fiscalYear': fiscalYear,
      'tacticsInfo': tactics != null
          ? tactics!.map((final tactic) => tactic.toJson()).toList()
          : [],
    };

    if (prevTactics != null &&
        !(tactics ?? []).any((final tactic) => tactic.subTactic == prevTactics)) {
      data['oldTacticSubType'] = prevTactics;
    }

    void putIfNotNull(final String key, final dynamic value) {
      if (value != null) data[key] = value;
    }

    putIfNotNull('topic', topic);
    putIfNotNull('primaryCampaign', primaryCampaign);
    putIfNotNull('parentProgramDescriptor', parentProgramDescriptor);
    putIfNotNull('programFamily', programFamily);
    putIfNotNull('programImplementation', programImplementation);
    putIfNotNull('audience', audience);
    putIfNotNull('marcomLead', marcomLead);
    putIfNotNull('mimUser', mimUser);

    return data;
  }
}

class Location {
  Location({
    this.region,
    this.country,
    this.isTranslationRequired,
    this.languageUsed,
  });

  factory Location.fromJson(final Map<String, dynamic> json) {
    return Location(
      region: json['region'],
      country: json['country'],
      isTranslationRequired: json['isTranslationRequired'],
      languageUsed: json['languageUsed'],
    );
  }

  final String? region;
  final String? country;
  final bool? isTranslationRequired;
  final String? languageUsed;

  Location copyWith({
    final String? region,
    final String? country,
    final bool? isTranslationRequired,
    final String? languageUsed,
  }) {
    return Location(
      region: region ?? this.region,
      country: country ?? this.country,
      isTranslationRequired:
          isTranslationRequired ?? this.isTranslationRequired,
      languageUsed: languageUsed ?? this.languageUsed,
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'region': region,
      'country': country,
      'isTranslationRequired': isTranslationRequired ?? false,
    };
    if (languageUsed != null) {
      data['languageUsed'] = languageUsed;
    }
    return data;
  }
}

class TacticInfo {
  TacticInfo({
    this.tactic,
    this.subTactic,
    this.emailGroup,
    this.numberOfTouches,
    this.location,
  }) {
    numberOfTouchesController = TextEditingController(
      text: numberOfTouches != null ? numberOfTouches.toString() : '1',
    );
  }

  String? tactic;
  String? subTactic;
  String? emailGroup;
  int? numberOfTouches;
  List<Location>? location;
  // 👇 Controller added here for easier lifecycle management
  late final TextEditingController numberOfTouchesController;

  void dispose() {
    numberOfTouchesController.dispose();
  }

  TacticInfo copyWith({
    final String? tactic,
    final String? subTactic,
    final String? emailGroup,
    final int? numberOfTouches,
    final List<Location>? location,
  }) {
    return TacticInfo(
      tactic: tactic ?? this.tactic,
      subTactic: subTactic ?? this.subTactic,
      emailGroup: emailGroup ?? this.emailGroup,
      numberOfTouches: numberOfTouches ?? this.numberOfTouches,
      location: location ?? this.location,
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'tacticSubType': subTactic,
      'numberOfTouches': int.tryParse(numberOfTouchesController.text) ?? 1,
      'location': location?.map((final loc) => loc.toJson()).toList() ?? [],
    };
    if (emailGroup != null) {
      data['emailGroup'] = emailGroup;
    }
    return data;
  }
}
