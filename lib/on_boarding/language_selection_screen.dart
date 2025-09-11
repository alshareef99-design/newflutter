import 'package:flutter/material.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Pages/Services/logout_dialog.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Widgets/MyContainer.dart';
import 'package:lsc/main.dart';
import 'package:lsc/on_boarding/on_boarding_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String selectedLang = "en";

  @override
  void initState() {
    super.initState();
    selectedLang = prefs.getString('language') ?? 'en';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF9FB6D5),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Spacer(
                flex: 1,
              ),
              Hero(
                tag: 'logo_mini',
                child: Image.asset(
                  "assets/Images/logo_mini.png", // ضع لوجو LSC هنا
                  width: 150,
                  height: 150,
                ),
              ),
              const SizedBox(height: 30),
              Spacer(
                flex: 1,
              ),
              Text(
                "changeTheLanguageOfTheApplication".tr,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    fontSize: 20),
              ),
              const SizedBox(height: 20),

              // زر اختيار اللغة
              GestureDetector(
                onTap: () async {
                  bool? done = await _showLanguageBottomSheet(context);
                  if (done != null) {
                    To(OnBoardingScreen());
                  }
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  margin: const EdgeInsets.symmetric(horizontal: 40),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(15),
                    color: Colors.white.withOpacity(0.5),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          if (selectedLang == "ar")
                            const CircleAvatar(
                              radius: 12,
                              backgroundImage:
                                  AssetImage("assets/Images/ar_logo.png"),
                            ),
                          if (selectedLang == "en")
                            const CircleAvatar(
                              radius: 12,
                              backgroundImage:
                                  AssetImage("assets/Images/en_logo.png"),
                            ),
                          const SizedBox(width: 8),
                          Text(
                            selectedLang == "ar" ? "العربية" : "English",
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      const Icon(Icons.keyboard_arrow_down),
                    ],
                  ),
                ),
              ),
              Spacer(
                flex: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future _showLanguageBottomSheet(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    return await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return StatefulBuilder(builder: (context, setState) {
          return Consumer<UiProvider>(
            builder: (context, provider, child) {
              return Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Center(
                          child: Container(
                            width: 48,
                            height: 4,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE6E8EC),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'changeTheLanguageOfTheApplication'.tr,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Divider(
                          height: 20,
                          thickness: 1,
                          color: const Color(0xFFE9EDF3),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              onTap: () async {
                                setState(() => selectedLang = 'ar');

                                if (selectedLang != null) {
                                  await prefs.setString(
                                      'language', selectedLang);
                                  uiProvider
                                      .changeLanguage(Locale(selectedLang));
                                }

                                // Navigator.pop(context);
                              },
                              tileColor: selectedLang == 'ar'
                                  ? customColors.secondary.withOpacity(0.2)
                                  : customColors.secondary.withOpacity(0.0),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  side: BorderSide(
                                      color: selectedLang == 'ar'
                                          ? customColors.secondary
                                          : customColors.hintPrimary)),
                              selectedColor:
                                  customColors.secondary.withOpacity(0.2),
                              horizontalTitleGap: 0,
                              title: const Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    "العربية",
                                    style: TextStyle(
                                        //  fontFamily:
                                        ),
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundImage:
                                        AssetImage("assets/Images/ar_logo.png"),
                                  ),
                                ],
                              ),
                              trailing: Radio<String>(
                                value: "ar",
                                groupValue: selectedLang,
                                onChanged: (value) {
                                  setState(() => selectedLang = value!);
                                  //  Navigator.pop(context);
                                },
                              ),
                            ),
                            SizedBox(
                              height: 15,
                            ),
                            ListTile(
                              onTap: () async {
                                setState(() => selectedLang = 'en');
                                if (selectedLang != null) {
                                  await prefs.setString(
                                      'language', selectedLang);
                                  uiProvider
                                      .changeLanguage(Locale(selectedLang));
                                }
                                //  Navigator.pop(context);
                              },
                              tileColor: selectedLang == 'en'
                                  ? customColors.secondary.withOpacity(0.2)
                                  : customColors.secondary.withOpacity(0.0),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  side: BorderSide(
                                      color: selectedLang == 'en'
                                          ? customColors.secondary
                                          : customColors.hintPrimary)),
                              horizontalTitleGap: 0,
                              title: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  const Text("English"),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundImage:
                                        AssetImage("assets/Images/en_logo.png"),
                                  ),
                                ],
                              ),
                              trailing: Radio<String>(
                                value: "en",
                                groupValue: selectedLang,
                                onChanged: (value) {
                                  setState(() => selectedLang = value!);
                                  // Navigator.pop(context);
                                },
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: () {
                                  Navigator.pop(context, true);
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: customColors.secondary,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14, horizontal: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  textStyle: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: uiProvider.fontFamily,
                                  ),
                                ),
                                child: Text('apply'.tr),
                              ),
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: CloseCircleButton(
                      onTap: () => Navigator.of(context).pop(false),
                    ),
                  ),
                ],
              );
            },
          );
        });
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                onTap: () {
                  setState(() => selectedLang = 'ar');
                  Navigator.pop(context);
                },
                leading: const CircleAvatar(
                  radius: 12,
                  backgroundImage: AssetImage("assets/Images/ar_logo.png"),
                ),
                title: const Text("العربية"),
                trailing: Radio<String>(
                  value: "ar",
                  groupValue: selectedLang,
                  onChanged: (value) {
                    setState(() => selectedLang = value!);
                    Navigator.pop(context);
                  },
                ),
              ),
              ListTile(
                onTap: () {
                  setState(() => selectedLang = 'en');
                  Navigator.pop(context);
                },
                leading: const CircleAvatar(
                  radius: 12,
                  backgroundImage: AssetImage("assets/Images/en_logo.png"),
                ),
                title: const Text("English"),
                trailing: Radio<String>(
                  value: "en",
                  groupValue: selectedLang,
                  onChanged: (value) {
                    setState(() => selectedLang = value!);
                    Navigator.pop(context);
                  },
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }
}
