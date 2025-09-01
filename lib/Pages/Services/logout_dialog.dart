import 'package:flutter/material.dart';

import '../../Helper/utilities.dart';

Future<bool?> showConfirmSignOutDialog(BuildContext context) {
  return showModalBottomSheet(backgroundColor: Colors.white,
    context: context, builder: (context) {
    return  SignOutDialog(
      title: 'sign-out'.tr,
      message: 'sign-outMessage'.tr,
      confirmText: 'sign-out'.tr,
      cancelText: 'sign-outCancel'.tr,
    );
  },);
/*  return showDialog<bool>(
    context: context,
    barrierDismissible:
    false, // نغلق الإغلاق بالضغط خارج النافذة لأن لدينا زر (X)
    builder: (context) => const SignOutDialog(
      title: 'تسجيل الخروج',
      message: 'هل أنت متأكد انك تريد تسجيل الخروج؟',
      confirmText: 'تسجيل الخروج',
      cancelText: 'لا، الرجوع',
    ),
  );*/
}

class SignOutDialog extends StatelessWidget {
  const SignOutDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmText,
    required this.cancelText,
  });

  final String title;
  final String message;
  final String confirmText;
  final String cancelText;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      constraints: const BoxConstraints(minWidth: 280, maxWidth: 420),
      child: Stack(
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
                  title,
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

                const SizedBox(height: 16),

                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                    color: Color(0xFF4B4F56),
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 30),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop(true); // تأكيد
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: cs.error, width: 1),
                          foregroundColor: cs.error,
                          padding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle:  TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            fontFamily: uiProvider.fontFamily,
                          ),
                        ),
                        child: Text(confirmText),
                      ),
                    ),
                    const SizedBox(width: 12),

                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          Navigator.of(context).pop(false);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: customColors.secondary,
                          padding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle:  TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            fontFamily: uiProvider.fontFamily,
                          ),
                        ),
                        child: Text(cancelText),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20,)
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
      ),
    );
  }
}

class CloseCircleButton extends StatelessWidget {
  const CloseCircleButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFE0E3E6)),

          ),
          child: const Center(
            child: Icon(
              Icons.close,
              size: 18,
              color: Color(0xFF4B4F56),
            ),
          ),
        ),
      ),
    );
  }
}