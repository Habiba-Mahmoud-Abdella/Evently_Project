
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/event_data_model.dart';

class FirebaseFirestoreService {
  static CollectionReference<EventDataModel> getCollectionReference() {
    return FirebaseFirestore.instance
        .collection(EventDataModel.collectionName)
        .withConverter<EventDataModel>(
      fromFirestore: (snapshot, _) =>
          EventDataModel.fromFirestore(snapshot.data()!),
      toFirestore: (eventData, _) => eventData.toFirestore(),
    );
  }

  static String? get currentUserId =>
      FirebaseAuth.instance.currentUser?.uid;

  // Create Event
  static Future<bool> createNewEvent(EventDataModel data) async {
    try {
      final userId = currentUserId;
      if (userId == null) return false;

      final collectionRef = getCollectionReference();
      final docRef = collectionRef.doc();

      data.eventID = docRef.id;
      data.userId = userId;

      await docRef.set(data);
      return true;
    } catch (error) {
      return false;
    }
  }

  // Get Current User Events
  static Future<List<EventDataModel>> getDataFromFirestore() async {
    final userId = currentUserId;
    if (userId == null) return [];

    final collectionRef = getCollectionReference();

    final data = await collectionRef
        .where("userId", isEqualTo: userId)
        .get();

    return data.docs.map((element) => element.data()).toList();
  }

  // Get Current User Favorites
  static Stream<QuerySnapshot<EventDataModel>> getStreamFavoriteData() {
    final userId = currentUserId;

    if (userId == null) {
      return const Stream.empty();
    }

    return getCollectionReference()
        .where("userId", isEqualTo: userId)
        .where("isFavorite", isEqualTo: true)
        .snapshots();
  }

  // Get All Current User Events Stream
  static Stream<QuerySnapshot<EventDataModel>> getAllUserEventsStream() {
    final userId = currentUserId;

    if (userId == null) {
      return const Stream.empty();
    }

    return getCollectionReference()
        .where("userId", isEqualTo: userId)
        .snapshots();
  }

  // Get Current User Events By Category
  static Stream<QuerySnapshot<EventDataModel>> getStreamData(
      String categoryName,
      ) {
    final userId = currentUserId;

    if (userId == null) {
      return const Stream.empty();
    }

    return getCollectionReference()
        .where("userId", isEqualTo: userId)
        .where("eventCategory", isEqualTo: categoryName)
        .snapshots();
  }

  // Delete Event
  Future<bool> deleteEvent(EventDataModel data) async {
    try {
      final userId = currentUserId;
      if (userId == null) return false;

      final collectionRef = getCollectionReference();
      final docRef = collectionRef.doc(data.eventID);

      final document = await docRef.get();

      if (!document.exists || document.data()?.userId != userId) {
        return false;
      }

      await docRef.delete();
      return true;
    } catch (error) {
      return false;
    }
  }

  // Update Event
  static Future<bool> updateEvent(EventDataModel data) async {
    try {
      final userId = currentUserId;
      if (userId == null) return false;

      final collectionRef = getCollectionReference();
      final docRef = collectionRef.doc(data.eventID);

      final document = await docRef.get();

      if (!document.exists || document.data()?.userId != userId) {
        return false;
      }

      data.userId = userId;

      await docRef.update(data.toFirestore());
      return true;
    } catch (error) {
      return false;
    }
  }
}
