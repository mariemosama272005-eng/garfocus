import 'package:dio/dio.dart';
import 'package:focus_flow/core/networking/apiEndPoint.dart';
import 'package:focus_flow/core/networking/dio_factory.dart';
import 'package:focus_flow/core/networking/error_handler.dart';
import 'package:focus_flow/core/services/local/local_helper.dart';
import 'package:focus_flow/featue/Authentication/data/repo/login_repo.dart';

class RegRepo {
  /// Registers a new user with the given credentials.
  static Future<bool> register({
    required String name,
    required String email,
    String? country,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await DioFactory.dio.post(
        ApiEndpoints.register,
        data: {
          "name": name,
          "email": email,
          if (country != null && country.isNotEmpty) "country": country,
          "password": password,
          "password_confirmation": passwordConfirmation,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        // Try extracting token if provided by the register endpoint
        String? token;
        if (data is Map) {
          token = data['token']?.toString() ??
              data['access_token']?.toString() ??
              data['data']?['token']?.toString() ??
              data['data']?['access_token']?.toString() ??
              data['authorisation']?['token']?.toString();

          final userData = data['data']?['user'] ?? data['user'] ?? data['data'];
          if (userData is Map) {
            final userName = userData['name']?.toString() ?? name;
            final userEmail = userData['email']?.toString() ?? email;
            await LocalHelper.prefs?.setString("user_name", userName);
            await LocalHelper.prefs?.setString("user_email", userEmail);
          } else {
            await LocalHelper.prefs?.setString("user_name", name);
            await LocalHelper.prefs?.setString("user_email", email);
          }
        } else {
          await LocalHelper.prefs?.setString("user_name", name);
          await LocalHelper.prefs?.setString("user_email", email);
        }

        if (country != null && country.isNotEmpty) {
          await LocalHelper.prefs?.setString("user_country", country);
        }

        // If a token was returned, save it
        if (token != null && token.isNotEmpty) {
          await LoginRepo.saveToken(token);
        }

        return true;
      }

      throw Exception('Registration failed. Please try again.');
    } on DioException catch (e) {
      throw Exception(DioErrorHandler.handle(e));
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      throw Exception(msg);
    }
  }

  /// Alias for backward compatibility
  static Future<bool> Register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) =>
      register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
}
