class RegionLocationModel {
  RegionLocationModel({
    required this.code,
    required this.countries,
  });
  final String code;
  final List<String> countries;
}

class RegionLocationResponse {
  RegionLocationResponse({required this.groups});

  factory RegionLocationResponse.fromJson(
    final Map<String, Map<String, String>?> json,
  ) {
    final groups = json.entries.map((final entry) {
      final List<String> countryList =
          List<String>.from(entry.value?.keys.toList() ?? []);
      return RegionLocationModel(code: entry.key, countries: countryList);
    }).toList();

    return RegionLocationResponse(groups: groups);
  }

  final List<RegionLocationModel> groups;

  Map<String, dynamic> toJson() {
    final countriesMap = {
      for (final group in groups) group.code: group.countries,
    };

    return {'countries': countriesMap};
  }
}
