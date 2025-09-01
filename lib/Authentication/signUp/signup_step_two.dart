import 'package:flutter/material.dart';
import 'package:lsc/Authentication/signUp/signup_step_three.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Pages/Profile/view_user_data.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Widgets/custom_app_bar.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:provider/provider.dart';

class SignupStepTwo extends StatefulWidget {
  final Map<String, dynamic> callBackValue;
  final String RequestID;
  const SignupStepTwo(
      {super.key, required this.callBackValue, required this.RequestID});

  @override
  State<SignupStepTwo> createState() => _SignupStepTwoState();
}

class _SignupStepTwoState extends State<SignupStepTwo> {
  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;
    bool isAR = uiProvider.isAr;
    return Scaffold(
      backgroundColor: customColors.primaryBG,
      resizeToAvoidBottomInset: true,
     // appBar: CustomAppBar(title: 'yourInfo'.tr,),
      body: Stack(
        children: [
          Positioned.fill(child: Image.asset('assets/Images/background_auth.png',fit: BoxFit.cover,)),

          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(
                height: 30,
              ),
              Container(
                width: double.infinity,
                margin: EdgeInsets.symmetric(horizontal: 25),
                padding: EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15)
                ),
                child: Center(
                  child: Text(
                    localizations.translate("yourInfo"),
                    style: TextStyle(
                      color: customColors.primaryText,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: ViewUserData(
                    callBackValue: widget.callBackValue,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(
                  bottom: MediaQuery.of(context).padding.bottom,
                ),
                child: DefaultButton(
                  text: localizations.translate("next"),
                  btnColor: customColors.secondary,
                  btnSHColor: customColors.secondaryH,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => SignupStepThree(
                          requestID: widget.RequestID,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
