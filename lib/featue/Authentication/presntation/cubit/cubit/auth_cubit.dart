import 'package:bloc/bloc.dart';
import 'package:focus_flow/featue/Authentication/data/repo/login_repo.dart';
import 'package:focus_flow/featue/Authentication/data/repo/reg_repo.dart';
import 'package:meta/meta.dart';

part 'auth_state.dart';

class AuthcubitCubit extends Cubit<AuthcubitState> {
  AuthcubitCubit() : super(AuthcubitInitial());

  Future<void> login({
    required String email,
    required String password,
  }) async {
    emit(LoginLoadingState());

    try {
      final success = await LoginRepo.login(
        email: email,
        password: password,
      );

      if (success) {
        emit(LoginSuccessState());
      } else {
        emit(LoginErrorState('Login failed. Please verify your credentials and try again.'));
      }
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '').trim();
      emit(LoginErrorState(
        message.isNotEmpty ? message : 'An unexpected error occurred during login. Please try again.',
      ));
    }
  }

  Future<void> register({
    required String name,
    required String email,
    String? country,
    required String password,
    required String passwordConfirmation,
  }) async {
    emit(RegisterLoadingState());

    try {
      final success = await RegRepo.register(
        name: name,
        email: email,
        country: country,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      if (success) {
        emit(RegisterSuccessState());
      } else {
        emit(RegisterErrorState('Registration failed. Please verify your data and try again.'));
      }
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '').trim();
      emit(RegisterErrorState(
        message.isNotEmpty ? message : 'An unexpected error occurred during registration. Please try again.',
      ));
    }
  }
}

typedef AuthCubit = AuthcubitCubit;
