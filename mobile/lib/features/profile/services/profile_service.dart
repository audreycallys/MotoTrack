import 'dart:typed_data';

import '../../../core/network/api_service.dart';

import '../models/profile_model.dart';

class ProfileService {
  ProfileService._();

  static const String _endpoint = '/api/profile';

  // GET PROFILE
  static Future<ProfileModel> getProfile() async {
    final response = await ApiService.get(_endpoint);

    return ProfileModel.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  // UPDATE PROFILE
  static Future<void> updateProfile({
    required String name,
    String? phone,
  }) async {
    await ApiService.patch(_endpoint, {
      'name': name.trim(),
      'phone': phone == null || phone.trim().isEmpty ? null : phone.trim(),
    });
  }

  // UPLOAD PROFILE PHOTO
  static Future<void> updateProfilePhoto({
    required Uint8List photoBytes,
    required String fileName,
    String? mimeType,
  }) async {
    await ApiService.patchMultipart(
      '$_endpoint/photo',
      fields: {},
      fieldName: 'photo',
      photoBytes: photoBytes,
      fileName: fileName,
      mimeType: mimeType,
    );
  }
}
