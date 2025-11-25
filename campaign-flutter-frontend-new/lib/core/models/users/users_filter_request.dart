class UsersFilterRequest {
  UsersFilterRequest({this.search, this.page, this.limit});

  final String? search;
  final int? page;
  final int? limit;

  Map<String, dynamic> toMap() {
    final Map<String, dynamic> params = {};
    if (search != null && search!.isNotEmpty) {
      params['search'] = search;
    }
    if (page != null) {
      params["page"] = page;
    }
    if (limit != null) {
      params["limit"] = limit;
    }
    return params;
  }

  UsersFilterRequest copyWith({
    final String? search,
    final int? page,
    final int? limit,
  }) {
    return UsersFilterRequest(
      search: search ?? this.search,
      page: page ?? this.page,
      limit: limit ?? this.limit,
    );
  }
}
