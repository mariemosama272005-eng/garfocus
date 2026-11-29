import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:focus_flow/core/routes/app_routes.dart';
import 'package:focus_flow/core/shared_wedgits/costumButton_wedgit.dart';
import 'package:focus_flow/core/shared_wedgits/textForm_wedgit.dart';
import 'package:focus_flow/core/themes/app_colors.dart';
import 'package:focus_flow/core/themes/app_textStyle.dart';
import 'package:focus_flow/core/utils/app_validator.dart';
import 'package:focus_flow/featue/Authentication/presntation/cubit/cubit/auth_cubit.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final formState = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passController = TextEditingController();
  bool _isLoadingDialogShowing = false;

  @override
  void dispose() {
    emailController.dispose();
    passController.dispose();
    super.dispose();
  }

  void _dismissLoadingDialog() {
    if (_isLoadingDialogShowing && mounted) {
      _isLoadingDialogShowing = false;
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Row(
            children: [
              Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error),
              8.horizontalSpace,
              const Text('Login Failed'),
            ],
          ),
          content: Text(
            message,
            style: TextStyle(fontSize: 14.sp),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
              },
              child: Text(
                'OK',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthcubitCubit, AuthcubitState>(
      listener: (context, state) {
        if (state is LoginLoadingState) {
          _isLoadingDialogShowing = true;
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) {
              return PopScope(
                canPop: false,
                child: AlertDialog(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  content: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.mainColor,
                    ),
                  ),
                ),
              );
            },
          );
        } else if (state is LoginSuccessState) {
          _dismissLoadingDialog();

          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.bottomNavbarScreen,
            (route) => false,
          );
        } else if (state is LoginErrorState) {
          _dismissLoadingDialog();
          _showErrorDialog(state.message);
        }
      },
      child: Form(
        key: formState,
        child: Column(
          children: [
            TextformWedgit(
              controller: emailController,
              hintT: "Enter your email",
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return "Email is required";
                }
                if (!AppValidator.isValidEmail(v.trim())) {
                  return "Please enter a valid email address";
                }
                return null;
              },
            ),

            15.verticalSpace,

            TextformWedgit(
              controller: passController,
              hintT: "Enter your password",
              isPass: true,
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return "Password is required";
                }
                if (v.length < 6) {
                  return "Password must be at least 6 characters";
                }
                return null;
              },
            ),

            10.verticalSpace,

            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.forgetpassScreen);
                },
                child: Text(
                  "Forgot Password?",
                  style: AppTextstyle.hintTextStyle(context),
                ),
              ),
            ),

            30.verticalSpace,

            BlocBuilder<AuthcubitCubit, AuthcubitState>(
              builder: (context, state) {
                final isLoading = state is LoginLoadingState;
                return MainbuttonWedgit(
                  title: isLoading ? "Logging in..." : "Login",
                  onTap: isLoading
                      ? null
                      : () {
                          if (formState.currentState?.validate() ?? false) {
                            context.read<AuthcubitCubit>().login(
                                  email: emailController.text.trim(),
                                  password: passController.text,
                                );
                          }
                        },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
