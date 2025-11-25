class EventCustomersRequest {
  EventCustomersRequest({this.eventId});

  String? eventId;

  Map<String, dynamic> toMap() {
    return {
      "eventId": eventId,
    };
  }

  EventCustomersRequest copyWith({
    final String? eventId,
  }) {
    return EventCustomersRequest(
      eventId: eventId ?? this.eventId,
    );
  }
}
