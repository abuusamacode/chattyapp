import 'package:cloud_firestore/cloud_firestore.dart';

class ContestProfileModel{
  final String HDID;
  final String name;
  final String address;
  final String email;
  final String status;
  final String userId;
  final String profileImage;
  final Timestamp updatedAt;

  ContestProfileModel({
    required this.HDID,
    required this.name,
    required this.userId,
    required this.address,
    required this.status,
    required this.email,
    required this.profileImage,
    required this.updatedAt,
  });

  static ContestProfileModel fromJson(Map<String, dynamic> json) {
    return ContestProfileModel(
      profileImage: (json['profileImage'] as String?) ?? '',
      updatedAt: (json['updatedAt'] as Timestamp?) ?? Timestamp.now(),
      status: (json['status'] as String?) ?? 'pending',
      HDID: (json['HDID'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      userId: (json['userId'] as String?) ?? '',
      address: (json['address'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
    );
  }

  ContestProfileModel copyWith({
    String? HDID,
    String? name,
    String? address,
    String? email,
    String? status,
    String? userId,
    String? profileImage,
    Timestamp? updatedAt,
  }) {
    return ContestProfileModel(
      HDID: HDID ?? this.HDID,
      name: name ?? this.name,
      address: address ?? this.address,
      email: email ?? this.email,
      status: status ?? this.status,
      userId: userId ?? this.userId,
      profileImage: profileImage ?? this.profileImage,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

}
