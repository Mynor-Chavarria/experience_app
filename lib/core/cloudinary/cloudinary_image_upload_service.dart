import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../config/app_env.dart';

class CloudinaryImageUploadService {
  const CloudinaryImageUploadService(this._dio);

  final Dio _dio;

  Future<String> uploadProductImage(
    XFile file, {
    required String productId,
  }) async {
    final cloudName = AppEnv.cloudinaryCloudName.trim();
    final uploadPreset = AppEnv.cloudinaryUploadPreset.trim();
    final folder = _buildProductFolder(productId);

    if (cloudName.isEmpty || uploadPreset.isEmpty) {
      throw StateError(
        'Missing Cloudinary config. Provide CLOUDINARY_CLOUD_NAME and '
        'CLOUDINARY_UPLOAD_PRESET with --dart-define.',
      );
    }

    if (productId.trim().isEmpty) {
      throw StateError('Missing product ID for Cloudinary upload.');
    }

    final bytes = await file.readAsBytes();
    final filename = file.name.isEmpty ? 'product-image.jpg' : file.name;
    final publicId = DateTime.now().millisecondsSinceEpoch.toString();
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename),
      'upload_preset': uploadPreset,
      'public_id': publicId,
      if (folder.isNotEmpty) ...{'asset_folder': folder, 'folder': folder},
    });

    final Response<Map<String, dynamic>> response;
    try {
      response = await _dio.post<Map<String, dynamic>>(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
    } on DioException catch (error) {
      throw CloudinaryUploadException.fromDio(error);
    }

    final secureUrl = response.data?['secure_url'] as String?;
    if (secureUrl == null || secureUrl.isEmpty) {
      throw const CloudinaryUploadException(
        'Cloudinary upload finished without a secure URL.',
      );
    }

    return secureUrl;
  }

  String _buildProductFolder(String productId) {
    final productFolder = productId.trim();
    final baseFolder = AppEnv.cloudinaryProductFolder.trim();

    if (baseFolder.isEmpty) return productFolder;

    return '${_trimSlashes(baseFolder)}/${_trimSlashes(productFolder)}';
  }

  String _trimSlashes(String value) {
    return value.replaceAll(RegExp(r'^/+|/+$'), '');
  }
}

class CloudinaryUploadException implements Exception {
  const CloudinaryUploadException(this.message);

  factory CloudinaryUploadException.fromDio(DioException error) {
    final response = error.response;
    final cloudinaryHeader = response?.headers.value('x-cld-error');
    final bodyMessage = _messageFromBody(response?.data);

    final details = bodyMessage ?? cloudinaryHeader;
    if (details != null && details.isNotEmpty) {
      return CloudinaryUploadException(details);
    }

    final statusCode = response?.statusCode;
    if (statusCode != null) {
      return CloudinaryUploadException(
        'Cloudinary rejected the upload. HTTP status: $statusCode.',
      );
    }

    return CloudinaryUploadException(
      error.message ?? 'Cloudinary upload failed.',
    );
  }

  final String message;

  @override
  String toString() => message;

  static String? _messageFromBody(Object? data) {
    if (data is Map<String, dynamic>) {
      final error = data['error'];
      if (error is Map<String, dynamic>) {
        return error['message'] as String?;
      }
      return data['message'] as String?;
    }

    if (data is String && data.isNotEmpty) {
      return data;
    }

    return null;
  }
}
