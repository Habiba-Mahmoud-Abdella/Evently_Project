import 'package:evently/core/constants/app_assets.dart';
import 'package:evently/core/extensions/dimensions_ext.dart';
import 'package:evently/core/extensions/padding_ext.dart';
import 'package:evently/core/extensions/validations.dart';
import 'package:evently/core/services/firebase_auth_serivce.dart';
import 'package:flutter/material.dart';

import '../../core/theme/color_palette.dart';
import '../../core/widgets/custom_text_field.dart';

class ForgetPasswordView extends StatefulWidget {
  const ForgetPasswordView({super.key});

  @override
  State<ForgetPasswordView> createState() => _ForgetPasswordViewState();
}

class _ForgetPasswordViewState extends State<ForgetPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _resetPassword() {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSending = true);
      FirebaseAuthService.sendPasswordResetEmail(_emailController.text.trim())
          .then((success) {
        if (!mounted) return;
        setState(() => _isSending = false);
        if (success) {
          Navigator.pop(context);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Forget Password"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 0.02.height),
                Image.asset(
                  AppAssets.forgetPasswordImg,
                  height: 0.35.height,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: 0.03.height),
                CustomTextField(
                  controller: _emailController,
                  hint: "Email",
                  keyboardType: TextInputType.emailAddress,
                  hintColor: ColorPalette.generalGreyColor,
                  onValidate: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "plz enter your email address";
                    }
                    if (!Validations.validateEmail(value)) {
                      return "plz enter a valid email address";
                    }
                    return null;
                  },
                  prefixIcon: const ImageIcon(
                    AssetImage(AppAssets.mailIcn),
                    color: ColorPalette.generalGreyColor,
                  ),
                ),
                SizedBox(height: 0.03.height),
                ElevatedButton(
                  onPressed: _isSending ? null : _resetPassword,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: ColorPalette.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                  ),
                  child: Text(
                    _isSending ? "Sending..." : "Reset Password",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: ColorPalette.white,
                    ),
                  ).setVerticalPadding(context, 0.015),
                ),
              ],
            ).setHorizontalPadding(context, 0.05),
          ),
        ),
      ),
    );
  }
}
