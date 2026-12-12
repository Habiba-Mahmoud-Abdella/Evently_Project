
import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:evently/core/routes/pages_route_name.dart';
import 'package:evently/core/services/firebase_auth_serivce.dart';
import 'package:evently/core/extensions/padding_ext.dart';
import 'package:evently/modules/layout/settings_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/color_palette.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  @override
  Widget build(BuildContext context) {
    var mediaQuery = MediaQuery.of(context);
    var theme = Theme.of(context);
    var provider = Provider.of<SettingsProvider>(context);

    return Scaffold(
      body: Column(
        children: [
          Container(
            height: mediaQuery.size.height * 0.25,
            width: double.infinity,
            padding:
                const EdgeInsets.only(top: 60, left: 20, right: 20, bottom: 20),
            decoration: const BoxDecoration(
              color: ColorPalette.primaryColor,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(64.0),
              ),
            ),
            child: Row(
              children: [
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        FirebaseAuth.instance.currentUser?.displayName?.isNotEmpty == true
                            ? FirebaseAuth.instance.currentUser!.displayName!
                            : 'User',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall?.copyWith(
                            color: ColorPalette.white,
                            fontWeight: FontWeight.bold),
                      ),
                      Text(
                        FirebaseAuth.instance.currentUser?.email ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                            color: ColorPalette.white,
                            fontWeight: FontWeight.bold),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: mediaQuery.size.height * 0.02,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Language",
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(
                height: mediaQuery.size.height * 0.02,
              ),
              CustomDropdown<String>(
                hintText: provider.currentLanguage == "en" ? "English" : "عربي",
                items: provider.languagesList,
                onChanged: (value) {
                  if (value == "English") provider.setCurrentLanguage("en");
                  if (value != "English") provider.setCurrentLanguage("ar");
                },
                decoration: CustomDropdownDecoration(
                  closedBorder:
                      Border.all(color: ColorPalette.primaryColor, width: 1.8),
                  closedBorderRadius: BorderRadius.circular(18.0),
                  closedSuffixIcon: const Icon(
                    Icons.arrow_drop_down_rounded,
                    size: 28,
                    color: ColorPalette.primaryColor,
                  ),
                ),
              ),
              SizedBox(
                height: mediaQuery.size.height * 0.04,
              ),
              Text(
                "Theme Mode",
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(
                height: mediaQuery.size.height * 0.02,
              ),
              CustomDropdown<String>(
                hintText: provider.isDark() ? "Dark" : "Light",
                items: provider.themeList,
                onChanged: (value) {
                  if (value == "Dark") provider.setCurrentTheme(ThemeMode.dark);
                  if (value == "Light") {
                    provider.setCurrentTheme(ThemeMode.light);
                  }
                },
                decoration: CustomDropdownDecoration(
                  closedBorder:
                      Border.all(color: ColorPalette.primaryColor, width: 1.8),
                  closedBorderRadius: BorderRadius.circular(18.0),
                  closedSuffixIcon: const Icon(
                    Icons.arrow_drop_down_rounded,
                    size: 28,
                    color: ColorPalette.primaryColor,
                  ),
                ),
              )
            ],
          ).setHorizontalPadding(context, 0.035),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await FirebaseAuthService.signOut();
                  if (!context.mounted) return;
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    PagesRouteName.signIn,
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.logout),
                label: const Text('Log Out'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorPalette.primaryColor,
                  foregroundColor: ColorPalette.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
