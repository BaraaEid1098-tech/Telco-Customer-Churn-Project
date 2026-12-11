import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/dependency_injection.dart';
import '../../../core/helpers/app_regex.dart';
import '../../../core/helpers/extension.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theming/app_colors.dart';
import '../../../core/theming/font_weight_helper.dart';
import '../../../core/widgets/app_text_button.dart';
import '../../../core/widgets/app_text_form_field.dart';
import '../logic/login_cubit.dart';
import '../logic/login_state.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<LoginCubit>(),
      child: Scaffold(
        backgroundColor: ColorsManager.ivory,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Dark Green Header Banner (Pine)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 32.0,
                  ),
                  decoration: const BoxDecoration(
                    color: ColorsManager.pine,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Welcome back',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeightHelper.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'See the risk. Understand why. Act.',
                        style: TextStyle(
                          fontSize: 14,
                          color: ColorsManager.mint,
                          fontWeight: FontWeightHelper.medium,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Brand Card inside Header (Forest)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: ColorsManager.forest,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: ColorsManager.mint.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(
                                color: ColorsManager.mint,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.analytics_outlined,
                                color: ColorsManager.pine,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'RetenScope',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeightHelper.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Explainable retention intelligence',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: ColorsManager.mint,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Form Section
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: BlocConsumer<LoginCubit, LoginState>(
                    listener: (context, state) {
                      if (state is Success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Login Successful!')),
                        );
                        context.pushReplacementNamed(Routes.dashboardScreen);
                      } else if (state is Error) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(state.error),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    builder: (context, state) {
                      final cubit = context.read<LoginCubit>();
                      return Form(
                        key: cubit.formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Sign in to your workspace',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeightHelper.bold,
                                color: ColorsManager.ink,
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'Email address',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeightHelper.semiBold,
                                color: ColorsManager.ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            AppTextFormField(
                              hintText: 'analyst@example.com',
                              backgroundColor: Colors.white,
                              controller: cubit.emailController,
                              validator: (value) {
                                if (value == null ||
                                    value.isEmpty ||
                                    !AppRegex.isEmailValid(value)) {
                                  return 'Please enter a valid email';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Password',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeightHelper.semiBold,
                                color: ColorsManager.ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            AppTextFormField(
                              hintText: '••••••••••••',
                              isObscureText: true,
                              backgroundColor: Colors.white,
                              controller: cubit.passwordController,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a valid password';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),
                            state is Loading
                                ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : SizedBox(
                                    width: double.infinity,
                                    child: AppTextButton(
                                      backgroundColor: ColorsManager.pine,
                                      onPressed: () {
                                        if (cubit.formKey.currentState!
                                            .validate()) {
                                          cubit.emitLoginStates();
                                        }
                                      },
                                      buttonText: 'Sign in',
                                      textStyle: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeightHelper.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                            const SizedBox(height: 24),
                            // Academic Product Prototype Box
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: ColorsManager.mint.withValues(
                                  alpha: 0.2,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: ColorsManager.mint.withValues(
                                    alpha: 0.5,
                                  ),
                                ),
                              ),
                              child: const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Academic product prototype',
                                    style: TextStyle(
                                      fontWeight: FontWeightHelper.bold,
                                      color: ColorsManager.pine,
                                      fontSize: 13,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Role-based access and live authentication are proposed implementation features.',
                                    style: TextStyle(
                                      color: ColorsManager.forest,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
