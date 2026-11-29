import 'package:dio/dio.dart';
import 'package:focus_flow/core/networking/apiEndPoint.dart';
import 'package:focus_flow/core/networking/dio_factory.dart';
import 'package:focus_flow/core/networking/error_handler.dart';
import 'package:focus_flow/core/services/local/local_helper.dart';
import 'package:focus_flow/core/utils/app_constans.dart';

class LoginRepo {
  /// Authenticates user with [email] and [password].
  static Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await DioFactory.dio.post(
        ApiEndpoints.login,
        data: {
          "email": email,
          "password": password,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        // Extract token from various backend formats
        String? token;
        if (data is Map) {
          token = data['token']?.toString() ??
              data['access_token']?.toString() ??
              data['data']?['token']?.toString() ??
              data['data']?['access_token']?.toString() ??
              data['authorisation']?['token']?.toString();

          // Save user data if returned
          final userData = data['data']?['user'] ?? data['user'] ?? data['data'];
          if (userData is Map) {
            final userName = userData['name']?.toString();
            final userEmail = userData['email']?.toString();
            if (userName != null && userName.isNotEmpty) {
              await LocalHelper.prefs?.setString("user_name", userName);
            }
            if (userEmail != null && userEmail.isNotEmpty) {
              await LocalHelper.prefs?.setString("user_email", userEmail);
            }
          }
        }

        if (token == null || token.isEmpty) {
          throw Exception('Login failed: Authentication token was not provided by the server.');
        }

        await saveToken(token);
        // Also persist user email
        await LocalHelper.prefs?.setString("user_email", email);
        return true;
      }

      throw Exception('Login failed. Please check your credentials and try again.');
    } on DioException catch (e) {
      throw Exception(DioErrorHandler.handle(e));
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      throw Exception(msg);
    }
  }

  /// Alias for backward compatibility
  static Future<bool> Login({
    required String email,
    required String password,
  }) =>
      login(email: email, password: password);

  /// Saves auth token in persistent storage
  static Future<void> saveToken(String token) async {
    await LocalHelper.prefs?.setString(
      AppConstans.userToken,
      token,
    );
  }

  /// Retrieves auth token from persistent storage
  static String? getToken() {
    return LocalHelper.getString(AppConstans.userToken);
  }

  /// Clears user session
  static Future<void> logout() async {
    await LocalHelper.prefs?.remove(AppConstans.userToken);
    await LocalHelper.prefs?.remove("user_name");
    await LocalHelper.prefs?.remove("user_email");
  }
}
