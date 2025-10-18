import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Widgets/MyContainer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  // البيانات (النصوص + الصور) => مترجمة من ملف اللغة
  final List<Map<String, String>> pages = [
    {
      "image": "assets/Images/onboarding1.png",
      "title": "onboarding1_title",
      "subtitle":
      "onboarding1_subtitle",
      "button": "next",
    },
    {
      "image": "assets/Images/onboarding2.png",
      "title": "onboarding2_title",
      "subtitle": "onboarding2_subtitle",
      "button": "next",
    },
    {
      "image": "assets/Images/onboarding3.png",
      "title": "onboarding3_title",
      "subtitle": "onboarding3_subtitle",
      "button": "start_now",
    },
  ];

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent/*uiProvider.isDarkMode ? customColors.primaryH : LogosColor*/,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
    return Consumer<UiProvider>(
  builder: (context, provider, child) {
  return Scaffold(
      body: Stack(
        children: [
          // PageView للخلفيات + النصوص
          PageView.builder(
            controller: _controller,
            itemCount: pages.length,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              return _buildPage(
                image: pages[index]["image"]!,
                title: pages[index]["title"]!,
                subtitle: pages[index]["subtitle"]!,
              );
            },
          ),

          // اللوجو + اللغة (ثابت أعلى الشاشة)
          SafeArea(
            child: Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8).copyWith(top: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(width: 40,),
                  Image.asset("assets/Images/logo_mini.png", height: 40), // اللوجو

                  _buildLangButton(),
                ],
              ),
            ),
          ),

          // المؤشرات + الزر
          Positioned(
            bottom: 24,
            left: 16,
            right: 16,
            child: Column(
              children: [
              //  _buildIndicators(),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2D5BB8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () async {
                      if (_currentPage == pages.length - 1) {
                        // Mark onboarding as complete
                        await uiProvider.completeOnboarding();
                        if (mounted) {
                          context.go('/login');
                        }
                      } else {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    child: Text(
                      pages[_currentPage]["button"].tr,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  },
);
  }

  Widget _buildPage(
      {required String image,
        required String title,
        required String subtitle}) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(image, fit: BoxFit.cover), // الخلفية
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.black.withOpacity(0.0),
                Colors.black.withOpacity(0.4),
                Colors.black.withOpacity(0.7),
                Colors.black.withOpacity(0.8),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: Container(
            height: MediaQuery.of(context).size.height*0.4,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(1),
                    Colors.white.withOpacity(0.2),
                    Colors.white.withOpacity(0.0),

                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,stops: [0.0,0.71,1

              ]
              ),
            ),
          ),
        ),

        Positioned.fill(
          child: Padding(

            padding: const EdgeInsets.all(24),
            child: Column(

              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                Text(
                  title.tr,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.start,
                ),
                const SizedBox(height: 12),
                Text(
                  subtitle.tr,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.white70,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.start,
                ),
                Divider(height: 50,),
                Row(

                  children: [
                    Expanded(child: _buildServiceItem("services1".tr)),
                    Expanded(child: _buildServiceItem("services2".tr)),
                    Expanded(child: _buildServiceItem("services3".tr)),
                  ],
                ),
                const SizedBox(height: 120), // مساحة للأزرار والمؤشرات
              ],
            ),
          ),
        ),
      ],
    );
  }


  Widget _buildServiceItem(String text) {
    return Row(
      mainAxisSize:MainAxisSize.min,
      children: [
        _dot(),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _dot() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 6),
      child: Icon(Icons.circle, size: 8, color: Colors.red),
    );
  }
  Widget _buildIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        pages.length,
            (index) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: _currentPage == index ? 10 : 8,
          height: _currentPage == index ? 10 : 8,
          decoration: BoxDecoration(
            color: _currentPage == index
                ? const Color(0xFF2D5BB8)
                : Colors.grey,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _buildLangButton() {
    bool isAR = uiProviderL.isAr;
    return MyContainer(
        onTap: () async {
          final prefs = await SharedPreferences.getInstance();
          if (isAR) {
            await prefs.setString('language', 'en');
            uiProvider.changeLanguage(const Locale('en'));
          } else {
            await prefs.setString('language', 'ar');
            uiProvider.changeLanguage(const Locale('ar'));
          }
        },
     // padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
      //  color: Colors.white,
        shape: BoxShape.circle,
      //  border: Border.all(color: Colors.grey.shade300),
      ),
      height: 35,
      width: 35,
      child: Image.asset(isAR?'assets/Images/ar_logo.png':'assets/Images/en_logo.png',fit: BoxFit.fill,),
    );
  }
}