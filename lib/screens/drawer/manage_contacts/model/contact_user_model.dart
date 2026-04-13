import '../../../../app_data/model/user_custom_variables.dart';

class ContactUserModel{
  final String username;
  final EmailModel email;
  final PhoneNoModel phone;
  final NameModel name;
  final AddressModel? address;
  final BioModel? bio;
  final DobModel? dob;
  final ProfileImageModel? profileImage;
  final GenderModel? gender;
  final int points;

  ContactUserModel({
    required this.username,
    required this.email,
    required this.phone,
    required this.name,
    required this.address,
    required this.bio,
    required this.dob,
    required this.profileImage,
    required this.gender,
    required this.points,
});

  static ContactUserModel fromJson({required Map<String, dynamic> json, required String identifier}) {
    return ContactUserModel(
      points: json['points'] as int,
      username:  json['username'] as String,
      email:  EmailModel.fromJson(json:json['email'] as Map<String, dynamic>, identifier: identifier),
      phone:  PhoneNoModel.fromJson(json:json['phone'] as Map<String, dynamic>, identifier: identifier),
      name:  NameModel.fromJson(json: json['name'] as Map<String, dynamic>, identifier: identifier) ,
      address:  json['address']!= null? AddressModel.fromJson(json: json['address'] as Map<String, dynamic>, identifier: identifier) : null,
      bio:  json['bio']!= null? BioModel.fromJson(json:json['bio'] as Map<String, dynamic>,identifier: identifier) : null,
      dob:  json['dob']!= null? DobModel.fromJson(json:json['dob'] as Map<String, dynamic>,identifier: identifier) : null,
      profileImage:   json['profileImage']!= null? ProfileImageModel.fromJson(json:json['profileImage'] as Map<String, dynamic>, identifier: identifier) : null,
      gender: json['gender'] != null? GenderModel.fromJson(json:json['gender'] as Map<String, dynamic>, identifier: identifier): null,
     );
  }
}