part of 'auth_cubit.dart';

@immutable
sealed class AuthcubitState {}

final class AuthcubitInitial extends AuthcubitState {}

// Login states
final class LoginLoadingState extends AuthcubitState {}
typedef loginLoadingState = LoginLoadingState;

final class LoginSuccessState extends AuthcubitState {}

final class LoginErrorState extends AuthcubitState {
  final String message;

  LoginErrorState(this.message);
}

// Register states
final class RegisterLoadingState extends AuthcubitState {}
typedef registerLoadingState = RegisterLoadingState;

final class RegisterSuccessState extends AuthcubitState {}

final class RegisterErrorState extends AuthcubitState {
  final String message;

  RegisterErrorState(this.message);
}

typedef AuthState = AuthcubitState;
typedef AuthInitial = AuthcubitInitial;
typedef LoginLoading = LoginLoadingState;
typedef LoginSuccess = LoginSuccessState;
typedef LoginError = LoginErrorState;
typedef RegisterLoading = RegisterLoadingState;
typedef RegisterSuccess = RegisterSuccessState;
typedef RegisterError = RegisterErrorState;
