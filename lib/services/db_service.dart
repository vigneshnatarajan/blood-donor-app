import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

/// Database service for Firestore operations
class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get _usersCollection => _firestore.collection('users');
  CollectionReference get _requestsCollection => _firestore.collection('requests');

  /// Create or update user profile in Firestore
  /// Called after successful Google Sign In
  Future<void> createUserProfile({
    required String uid,
    required String email,
    required String displayName,
  }) async {
    try {
      // Check if user already exists
      final docSnapshot = await _usersCollection.doc(uid).get();
      
      if (!docSnapshot.exists) {
        // Create new user profile with default values
        await _usersCollection.doc(uid).set({
          'email': email,
          'display_name': displayName,
          'is_donor': false,
          'blood_group': '',
          'phone': '',
        });
      }
      // If user exists, we don't overwrite their data
    } catch (e) {
      print('Error creating user profile: $e');
      rethrow;
    }
  }

  /// Get user profile by UID
  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final doc = await _usersCollection.doc(uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }

  /// Stream of user profile for real-time updates
  Stream<UserModel?> userProfileStream(String uid) {
    return _usersCollection.doc(uid).snapshots().map((doc) {
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    });
  }

  /// Toggle donor availability status
  Future<void> toggleDonorStatus(String uid, bool isAvailable) async {
    try {
      await _usersCollection.doc(uid).update({
        'is_donor': isAvailable,
      });
    } catch (e) {
      print('Error toggling donor status: $e');
      rethrow;
    }
  }

  /// Update user's blood group
  Future<void> updateBloodGroup(String uid, String bloodGroup) async {
    try {
      await _usersCollection.doc(uid).update({
        'blood_group': bloodGroup,
      });
    } catch (e) {
      print('Error updating blood group: $e');
      rethrow;
    }
  }

  /// Update user's phone number
  Future<void> updatePhone(String uid, String phone) async {
    try {
      await _usersCollection.doc(uid).update({
        'phone': phone,
      });
    } catch (e) {
      print('Error updating phone: $e');
      rethrow;
    }
  }

  /// Create a new blood request
  /// Returns the document ID if successful
  Future<String?> createBloodRequest({
    required String requesterUid,
    required String patientName,
    required String bloodGroup,
    required String hospitalName,
    String? contactPhone,
  }) async {
    try {
      final docRef = await _requestsCollection.add({
        'requester_uid': requesterUid,
        'patient_name': patientName,
        'blood_group': bloodGroup,
        'hospital_name': hospitalName,
        'status': 'OPEN',
        'created_at': FieldValue.serverTimestamp(),
        'contact_phone': contactPhone,
      });
      return docRef.id;
    } catch (e) {
      print('Error creating blood request: $e');
      return null;
    }
  }

  /// Get stream of open blood requests
  /// Ordered by creation time (newest first)
  Stream<List<BloodRequest>> getOpenRequests() {
    return _requestsCollection
        .where('status', isEqualTo: 'OPEN')
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BloodRequest.fromFirestore(doc))
          .toList();
    });
  }

  /// Close a blood request (mark as fulfilled)
  Future<void> closeRequest(String requestId) async {
    try {
      await _requestsCollection.doc(requestId).update({
        'status': 'CLOSED',
      });
    } catch (e) {
      print('Error closing request: $e');
      rethrow;
    }
  }

  /// Get requests created by a specific user
  Stream<List<BloodRequest>> getUserRequests(String uid) {
    return _requestsCollection
        .where('requester_uid', isEqualTo: uid)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BloodRequest.fromFirestore(doc))
          .toList();
    });
  }
}