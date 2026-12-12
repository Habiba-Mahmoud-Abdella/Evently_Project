
import 'package:evently/core/constants/app_assets.dart';
import 'package:evently/core/extensions/center_ext.dart';
import 'package:evently/core/extensions/dimensions_ext.dart';
import 'package:evently/core/extensions/padding_ext.dart';
import 'package:evently/core/routes/pages_route_name.dart';
import 'package:evently/core/services/firebase_auth_serivce.dart';
import 'package:evently/core/theme/color_palette.dart';
import 'package:evently/core/widgets/custom_text_field.dart';
import 'package:evently/main.dart';
import 'package:flutter/material.dart';

import '../../core/extensions/validations.dart';

class SignInView extends StatefulWidget {
  const SignInView({super.key});

  @override
  State<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<SignInView> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior:
          ScrollViewKeyboardDismissBehavior.onDrag,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom -
                  MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    AppAssets.eventlyAppLogo,
                    height: 0.25.height,
                  ),

                  CustomTextField(
                    controller: _emailController,
                    hint: "Email",
                    hintColor: ColorPalette.generalGreyColor,
                    onValidate: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "plz enter your email address";
                      }
                      if (!Validations.validateEmail(value)) {
                        return "plz enter your a valid email address";
                      }
                      return null;
                    },
                    prefixIcon: const ImageIcon(
                      AssetImage(AppAssets.mailIcn),
                      color: ColorPalette.generalGreyColor,
                    ),
                  ).setOnlyPadding(context, 0.03, 0.015, 0.0, 0.0),

                  CustomTextField(
                    controller: _passwordController,
                    isPassword: true,
                    maxLines: 1,
                    hint: "Password",
                    hintColor: ColorPalette.generalGreyColor,
                    onValidate: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "plz enter your password";
                      }
                      return null;
                    },
                    prefixIcon: const ImageIcon(
                      AssetImage(AppAssets.lockIcn),
                      color: ColorPalette.generalGreyColor,
                    ),
                  ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        navigatorKey.currentState!
                            .pushNamed(PagesRouteName.forgetPassword);
                      },
                      child: Text(
                        "Forget Password?",
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: ColorPalette.primaryColor,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                          decorationColor: ColorPalette.primaryColor,
                        ),
                      ),
                    ),
                  ),

                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        FirebaseAuthService.login(
                          emailAddress: _emailController.text.trim(),
                          password: _passwordController.text,
                        ).then((value) {
                          if (!mounted) return;

                          if (value) {
                            navigatorKey.currentState!
                                .pushNamedAndRemoveUntil(
                              PagesRouteName.layout,
                                  (route) => false,
                            );
                          }
                        });
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: ColorPalette.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                    ),
                    child: Text(
                      "Login",
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: ColorPalette.white,
                      ),
                    ).setVerticalPadding(context, 0.015),
                  ).setVerticalPadding(context, 0.025),

                  Text.rich(
                    textAlign: TextAlign.center,
                    TextSpan(
                      children: [
                        TextSpan(
                          text: "Don’t Have Account ? ",
                          style: theme.textTheme.titleMedium,
                        ),
                        WidgetSpan(
                          child: GestureDetector(
                            onTap: () {
                              navigatorKey.currentState!
                                  .pushNamed(PagesRouteName.signUp);
                            },
                            child: Text(
                              "Create Account",
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: ColorPalette.primaryColor,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                                decorationColor: ColorPalette.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ).setCenter().setHorizontalPadding(context, 0.05),
            ),
          ),
        ),
      ),
    );
  }
}
