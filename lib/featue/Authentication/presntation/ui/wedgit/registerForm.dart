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

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final formState = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passController = TextEditingController();
  final confirmPassController = TextEditingController();
  String? selectedCountry;
  bool _isLoadingDialogShowing = false;

  static const List<String> _countries = [
    'Egypt',
    'Saudi Arabia',
    'United Arab Emirates',
    'Kuwait',
    'Qatar',
    'Jordan',
    'Morocco',
    'United States',
    'United Kingdom',
    'Canada',
    'Germany',
    'France',
  ];

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passController.dispose();
    confirmPassController.dispose();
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
              const Text('Registration Failed'),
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
        // Loading
        if (state is RegisterLoadingState) {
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
        }

        // Register Success
        else if (state is RegisterSuccessState) {
          _dismissLoadingDialog();

          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.bottomNavbarScreen,
            (route) => false,
          );
        }

        // Register Error
        else if (state is RegisterErrorState) {
          _dismissLoadingDialog();
          _showErrorDialog(state.message);
        }
      },
      child: Form(
        key: formState,
        child: Column(
          children: [
            TextformWedgit(
              controller: nameController,
              hintT: "Username",
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return "Username is required";
                }
                if (v.trim().length < 2) {
                  return "Username must be at least 2 characters";
                }
                return null;
              },
            ),
            15.verticalSpace,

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

            DropdownButtonFormField<String>(
              initialValue: selectedCountry,
              isExpanded: true,
              dropdownColor: Theme.of(context).cardColor,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 16.sp,
              ),
              decoration: InputDecoration(
                fillColor: Theme.of(context).cardColor,
                filled: true,
                hintText: "Select your country",
                hintStyle: AppTextstyle.hintTextStyle(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                    width: 1.5,
                  ),
                ),
              ),
              items: _countries
                  .map(
                    (country) => DropdownMenuItem<String>(
                      value: country,
                      child: Text(country),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedCountry = value;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Country is required";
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
                if (!AppValidator.isPasswordValid(v)) {
                  return "Password must be at least 8 chars, with uppercase, lowercase, number & special char";
                }
                return null;
              },
            ),
            15.verticalSpace,

            TextformWedgit(
              controller: confirmPassController,
              hintT: "Confirm password",
              isPass: true,
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return "Please confirm your password";
                }
                if (v != passController.text) {
                  return "Passwords do not match";
                }
                return null;
              },
            ),
            15.verticalSpace,

            30.verticalSpace,
            BlocBuilder<AuthcubitCubit, AuthcubitState>(
              builder: (context, state) {
                final isLoading = state is RegisterLoadingState;
                return MainbuttonWedgit(
                  title: isLoading ? "Registering..." : "Register",
                  onTap: isLoading
                      ? null
                      : () {
                          if (formState.currentState?.validate() ?? false) {
                            context.read<AuthcubitCubit>().register(
                                  name: nameController.text.trim(),
                                  email: emailController.text.trim(),
                                  country: selectedCountry,
                                  password: passController.text,
                                  passwordConfirmation:
                                      confirmPassController.text,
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
