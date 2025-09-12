import 'package:flutter/material.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Pages/AvailablePackages/available_packages.dart';
import 'package:lsc/Widgets/default_button.dart';

class UnsubscribeView extends StatelessWidget {
  const UnsubscribeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.1,
          ),
          Image.asset(
            "assets/Images/unsubscribe_icon.png", // ضع مسار الصورة عندك
            width: MediaQuery.of(context).size.width * 0.5,
            height: MediaQuery.of(context).size.width * 0.5,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 20),
          Text("UnsubscribeMessage".tr,
              style: TextStyle(
                fontSize: 22,
                height: 2,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center),
          const SizedBox(height: 25),
          DefaultButton(
            text: "discoverPackages".tr,
            onTap: () {
              To(AvailablePackages());
            },
            btnColor: customColors.secondary,
            btnSHColor: Colors.white,
          ),
        ],
      ),
    );
    ;
  }
}
