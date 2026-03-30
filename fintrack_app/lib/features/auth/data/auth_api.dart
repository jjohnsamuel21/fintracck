import 'package:dio/dio.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../domain/user_model.dart';

/// Raw API calls for auth — no business logic here.
class AuthApi {
  final Dio _dio;
  const AuthApi(this._dio);

  Future<ApiResult<Map<String, String>>> signInWithFirebaseToken({
    required String firebaseToken,
    required bool isPhone,
  }) async {
    final endpoint =
        isPhone ? ApiEndpoints.authPhoneVerify : ApiEndpoints.authGoogle;
    try {
      final response =
          await _dio.post(endpoint, data: {'firebase_token': firebaseToken});
      return ApiSuccess({
        'access_token': response.data['access_token'] as String,
        'refresh_token': response.data['refresh_token'] as String,
      });
    } on DioException catch (e) {
      return ApiError(mapDioError(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<UserModel>> getMe() async {
    try {
      final response = await _dio.get(ApiEndpoints.usersMe);
      return ApiSuccess(UserModel.fromJson(
          response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiError(mapDioError(e), statusCode: e.response?.statusCode);
    }
  }

  Future<ApiResult<void>> logout({required String refreshToken}) async {
    try {
      await _dio.delete(
        ApiEndpoints.authLogout,
        data: {'refresh_token': refreshToken},
      );
      return const ApiSuccess(null);
    } on DioException catch (e) {
      return ApiError(mapDioError(e));
    }
  }
}
