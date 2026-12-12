
class EventDataModel {
  static const String collectionName = "EventDataCollection";

  String eventID;
  String eventTitle;
  String eventDescription;
  String eventCategory;
  String eventImage;
  String eventLocation;
  double? latitude;
  double? longitude;
  DateTime eventDate;
  bool isFavorite;
  String userId;

  EventDataModel({
    this.eventID = "",
    required this.eventTitle,
    required this.eventDescription,
    required this.eventCategory,
    required this.eventImage,
    required this.eventDate,
    this.eventLocation = '',
    this.latitude,
    this.longitude,
    this.isFavorite = false,
    this.userId = "",
  });

  factory EventDataModel.fromFirestore(Map<String, dynamic> json) {
    return EventDataModel(
      eventID: json["eventID"] ?? "",
      eventTitle: json["eventTitle"] ?? "",
      eventDescription: json["eventDescription"] ?? "",
      eventCategory: json["eventCategory"] ?? "",
      eventImage: json["eventImage"] ?? "",
      eventLocation: json["eventLocation"] ?? "",
      latitude: (json["latitude"] as num?)?.toDouble(),
      longitude: (json["longitude"] as num?)?.toDouble(),
      eventDate: DateTime.fromMillisecondsSinceEpoch(
        (json["eventDate"] as num).toInt(),
      ),
      isFavorite: json["isFavorite"] ?? false,
      userId: json["userId"] ?? "",
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      "eventID": eventID,
      "eventTitle": eventTitle,
      "eventDescription": eventDescription,
      "eventCategory": eventCategory,
      "eventImage": eventImage,
      "eventLocation": eventLocation,
      if (latitude != null) "latitude": latitude,
      if (longitude != null) "longitude": longitude,
      "eventDate": eventDate.millisecondsSinceEpoch,
      "isFavorite": isFavorite,
      "userId": userId,
    };
  }
}
