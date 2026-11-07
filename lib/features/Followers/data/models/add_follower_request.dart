import 'package:dio/dio.dart';

class AddFollowerRequest {
  final String name;
  final String email;
  final String phone;
  final String address;
  final String gender;
  final String? qualification;
  final String? professionalStatus;
  final String password;
  final String passwordConfirmation;
  final int privacyAgree;
  final String birthDate;

  const AddFollowerRequest({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.gender,
    this.qualification,
    this.professionalStatus,
    required this.password,
    required this.passwordConfirmation,
    this.privacyAgree = 1,
    required this.birthDate,
  });

  Future<FormData> toFormData() async {
    final map = <String, dynamic>{
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'gender': gender,
      'password': password,
      'password_confirmation': passwordConfirmation,
      'privacy_agree': privacyAgree,
      'birth_date': birthDate,
    };

    if (qualification != null && qualification!.isNotEmpty) {
      map['qualification'] = qualification;
    }
    if (professionalStatus != null && professionalStatus!.isNotEmpty) {
      map['professional_status'] = professionalStatus;
    }

    return FormData.fromMap(map);
  }
}
