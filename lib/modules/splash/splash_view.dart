import 'dart:async';

import 'package:evently/core/constants/app_assets.dart';
import 'package:evently/core/routes/pages_route_name.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      final destination = FirebaseAuth.instance.currentUser == null
          ? PagesRouteName.signIn
          : PagesRouteName.layout;
      Navigator.pushNamedAndRemoveUntil(context, destination, (_) => false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset(
          AppAssets.eventlyAppLogo,
          height: MediaQuery.of(context).size.height * 0.25,
        ),
      ),
    );
  }
}
