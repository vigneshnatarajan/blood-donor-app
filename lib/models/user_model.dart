import 'package:cloud_firestore/cloud_firestore.dart';

/// User model representing a user in the system
/// Can be both a donor and a requester
class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final bool isDonor; // Toggles donor availability
  final String bloodGroup;
  final String phone;

  UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.isDonor = false,
    this.bloodGroup = '',
    this.phone = '',
  });

  /// Convert Firestore document to UserModel
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      displayName: data['display_name'] ?? '',
      isDonor: data['is_donor'] ?? false,
      bloodGroup: data['blood_group'] ?? '',
      phone: data['phone'] ?? '',
    );
  }

  /// Convert UserModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'display_name': displayName,
      'is_donor': isDonor,
      'blood_group': bloodGroup,
      'phone': phone,
    };
  }

  /// Create a copy with updated fields
  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    bool? isDonor,
    String? bloodGroup,
    String? phone,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      isDonor: isDonor ?? this.isDonor,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      phone: phone ?? this.phone,
    );
  }
}

/// Blood Request model for urgent blood needs
class BloodRequest {
  final String id;
  final String requesterUid;
  final String patientName;
  final String bloodGroup;
  final String hospitalName;
  final String status; // 'OPEN' or 'CLOSED'
  final DateTime createdAt;
  final String? contactPhone;

  BloodRequest({
    required this.id,
    required this.requesterUid,
    required this.patientName,
    required this.bloodGroup,
    required this.hospitalName,
    required this.status,
    required this.createdAt,
    this.contactPhone,
  });

  /// Convert Firestore document to BloodRequest
  factory BloodRequest.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BloodRequest(
      id: doc.id,
      requesterUid: data['requester_uid'] ?? '',
      patientName: data['patient_name'] ?? '',
      bloodGroup: data['blood_group'] ?? '',
      hospitalName: data['hospital_name'] ?? '',
      status: data['status'] ?? 'OPEN',
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      contactPhone: data['contact_phone'],
    );
  }

  /// Convert BloodRequest to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'requester_uid': requesterUid,
      'patient_name': patientName,
      'blood_group': bloodGroup,
      'hospital_name': hospitalName,
      'status': status,
      'created_at': Timestamp.fromDate(createdAt),
      'contact_phone': contactPhone,
    };
  }
}