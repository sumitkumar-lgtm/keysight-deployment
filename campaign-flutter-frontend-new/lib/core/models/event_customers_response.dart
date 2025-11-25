class EventCustomersResponse {
  EventCustomersResponse({required this.eventCustomers});

  factory EventCustomersResponse.fromMap(final Map<String, dynamic> json) {
    return EventCustomersResponse(
      eventCustomers: json["eventCustomers"] != null
          ? (json['eventCustomers'] as List)
              .map(
                (final eventCustomer) => EventCustomer.fromMap(eventCustomer),
              )
              .toList()
          : [],
    );
  }
  final List<EventCustomer> eventCustomers;
}

class EventCustomer {
  EventCustomer({this.name, this.email, this.checkInTime, this.status});

  factory EventCustomer.fromMap(final Map<String, dynamic> map) {
    return EventCustomer(
      name: map["name"],
      email: map["email"],
      checkInTime: map["checkInTime"],
      status: map["status"],
    );
  }

  final String? name;
  final String? email;
  final String? checkInTime;
  final String? status;

  Map<String, dynamic> toMap() {
    return {
      "name": name,
      "email": email,
      "checkInTime": checkInTime,
      "status": status,
    };
  }

  EventCustomer copyWith({
    final String? name,
    final String? email,
    final String? checkInTime,
    final String? status,
  }) {
    return EventCustomer(
      name: name ?? this.name,
      email: email ?? this.email,
      checkInTime: checkInTime ?? this.checkInTime,
      status: status ?? this.status,
    );
  }
}
