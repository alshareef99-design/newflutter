import 'package:flutter/material.dart';
import 'package:lsc/Authentication/login_form.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/branches.dart';
import 'package:lsc/Models/drop_down_item.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Widgets/background_auth.dart';
import 'package:lsc/Widgets/custom_alert_dialog.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/drop_down_items.dart';
import 'package:lsc/Widgets/password_text_field.dart';
import 'package:lsc/Widgets/text_field_without_icon.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignupStepThree extends StatefulWidget {
  final String requestID;

  const SignupStepThree({super.key, required this.requestID});

  @override
  State<SignupStepThree> createState() => _SignupStepThreeState();
}

class _SignupStepThreeState extends State<SignupStepThree> {
  List<Branches> branches = [];
  bool isLoading = false;
  String error = "";
  TextEditingController phone = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController confirmPassword = TextEditingController();
  String selectedBranch = "";
  bool isLoadingBranches = true;

  getAllBranches() async {
    try {
      var fetchedBranches = await OtherApis.getBranches();
      setState(() {
        branches = fetchedBranches;
        isLoadingBranches = false;
      });
    } catch (ex) {
      print("object");
      print(ex);
    }
  }

  @override
  void initState() {
    super.initState();
    getAllBranches();
  }

  bool validateForm() {
    setState(() {
      error = "";
    });

    if (!RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$")
        .hasMatch(email.text.trim())) {
      setState(() {
        error = "Invalid email format.";
      });
    }

    if (password.text.length < 8) {
      setState(() {
        error = "Password must be at least 8 characters.";
      });
    }
    if (phone.text == "") {
      setState(() {
        error = "Please Enter Your Phone.";
      });
    }

    if (selectedBranch == "") {
      setState(() {
        error = "Please Select Branch.";
      });
    }

    if (password.text != confirmPassword.text) {
      print("password");
      setState(() {
        error = "Passwords do not match.";
      });
    }
    if (error == "") {
      return true;
    } else {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;
    bool isAR = uiProvider.isAr;
    print("branches.isEmpty");
    print(branches.isEmpty);
    return Scaffold(
      backgroundColor: customColors.tertiaryBG,
      resizeToAvoidBottomInset: true,
      body: BackgroundAuth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              height: 30,
            ),
            Container(
              width: 135,
              height: 135,
              margin: const EdgeInsets.only(
                bottom: 30,
              ),
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              child: Image.asset('assets/Images/logo_mini.png'),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    localizations.translate('lastStep'),
                    style: TextStyle(
                      fontSize: 22,
                      fontFamily: uiProvider.fontFamily,
                      fontWeight: FontWeight.w600,
                      color: customColors.primaryText,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 15,
                ),
                Text(localizations.translate('phone'),style: TextStyle(fontSize: 16,fontWeight: FontWeight.w700),),
                SizedBox(height: 10,),
                TextFieldWithoutIcon(
                  hint: '',
                  controller: phone,
                  isMobile: true,
                  numbersOnly: true,
                  prefixText: "+ 966",
                  onTextChange: (value) {},
                ),
                const SizedBox(height: 15),
                Text(localizations.translate('email'),style: TextStyle(fontSize: 16,fontWeight: FontWeight.w700),),
                SizedBox(height: 10,),
                TextFieldWithoutIcon(
                  text: localizations.translate('email'),
                  controller: email,
                  onTextChange: (value) {},
                  defaultKey: TextInputType.emailAddress,
                ),
                const SizedBox(height: 15),
                if (isLoadingBranches) ...[
                  CircularProgressIndicator(
                    color: customColors.primaryText,
                  )
                ] else if (branches.isNotEmpty) ...[
                  Text(localizations.translate('branch'),style: TextStyle(fontSize: 16,fontWeight: FontWeight.w700),),
                  SizedBox(height: 10,),
                  DropDownItems(
                    onChange: (value) {
                      setState(() {
                        selectedBranch = value;
                      });
                    },
                    onSave: () {},
                    title: localizations.translate("branch"),
                    items: branches
                        .map(
                          (ele) => DropDownItem(
                            id: ele.name.toString(),
                            name: ele.branchName.toString(),
                          ),
                        )
                        .toList(),
                    initialValue: "",
                  ),
                ],
                const SizedBox(height: 15),
                Text(localizations.translate('password'),style: TextStyle(fontSize: 16,fontWeight: FontWeight.w700),),
                SizedBox(height: 10,),
                PasswordTextField(
                  text: localizations.translate('password'),
                  controller: password,
                  onTextChange: (value) {},
                ),
                const SizedBox(height: 15),
                Text(localizations.translate('confirmPassword'),style: TextStyle(fontSize: 16,fontWeight: FontWeight.w700),),
                SizedBox(height: 10,),
                PasswordTextField(
                  text: localizations.translate('confirmPassword'),
                  controller: confirmPassword,
                  onTextChange: (value) {},
                ),
                const SizedBox(height: 15),
                Text(
                  localizations.translate('pswdmessage'),
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: uiProvider.fontFamily,
                    fontWeight: FontWeight.w600,
                    color: Colors.red,
                  ),
                ),
                Text(
                  error,
                  style: TextStyle(color: customColors.primary, fontSize: 18),
                ),
                const SizedBox(height: 15),
                isLoading
                    ? CircularProgressIndicator(color: customColors.secondary)
                    : DefaultButton(
                        text: localizations.translate('sign'),
                        btnColor: customColors.secondary,
                        btnSHColor: customColors.secondaryH,
                        onTap: () async {
                          if (validateForm()) {
                            try {
                              Map<String, String> signUpForm = {
                                "phone": phone.text,
                                "email": email.text,
                                "password": password.text,
                                "confirmPassword": confirmPassword.text,
                                "branch": selectedBranch,
                                "request_id": widget.requestID
                              };
                              var a = await Authorization.registerUser(
                                  signUpForm);
                              print("signUpForm : }");
                              print(a);

                              await showDialog(
                                barrierColor: Colors.black26,
                                context: context,
                                builder: (cont) {
                                  return CustomAlertDialog(
                                    title: localizations
                                        .translate("accountSuccessfully"),
                                    description: "",
                                    backColor: customColors.secondaryBG,
                                    height: 180,
                                    confirmText:
                                        localizations.translate("itsOk"),
                                    submitColor: customColors.success,
                                    textColor: customColors.primaryText,
                                    pop: true,
                                    onConfirm: () {},
                                  );
                                },
                              );
                              // Navigator.of(context).pushReplacement(
                              //   MaterialPageRoute(
                              //     builder: (context) => const LoginForm(),
                              //   ),
                              // );
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                    builder: (context) => const LoginForm()),
                                (Route<dynamic> route) => false,
                              );
                            } catch (ex) {
                              await showDialog(
                                barrierColor: Colors.black26,
                                context: context,
                                builder: (cont) {
                                  return CustomAlertDialog(
                                    title: ex.toString(),
                                    description: "",
                                    backColor: customColors.secondaryBG,
                                    height: 180,
                                    confirmText:
                                        localizations.translate("itsOk"),
                                    submitColor: customColors.primary,
                                    textColor: customColors.primaryText,
                                    pop: true,
                                    onConfirm: () {},
                                  );
                                },
                              );
                            }
                          }
                        },
                      ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
