import 'package:flutter/material.dart';

// ignore: must_be_immutable
class CustomAlertDialog extends StatefulWidget {
  final String title, description;
  final Color backColor;
  final Color textColor;
  String? confirmText;
  String? cancelText;
  bool? pop;
  bool? showCancle;
  double? height;
  double? width;
  Color? submitColor;

  final Function onConfirm;

  CustomAlertDialog(
      {Key? key,
        required this.title,
        required this.description,
        required this.onConfirm,
        required this.backColor,
        required this.textColor,
        this.confirmText,
        this.height = 160,
        this.width = 475,
        this.submitColor = const Color.fromRGBO(238, 47, 47, 1),
        this.showCancle,
        this.pop,
        this.cancelText})
      : super(key: key);

  @override
  State<CustomAlertDialog> createState() => _CustomAlertDialogState();
}

class _CustomAlertDialogState extends State<CustomAlertDialog> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      elevation: 0,
      backgroundColor: widget.backColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
      ),
      child: Container(
        width: widget.width!,
        height: widget.height!,
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.topEnd,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  widget.title,
                  textAlign: TextAlign.right,
                  style:  TextStyle(
                    color: widget.textColor,
                    fontSize: 18,
                    fontFamily: 'almarai',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.topEnd,
              child: Text(
                widget.description,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  color: Color(0xFF475467),
                  fontSize: 14,
                  fontFamily: 'almarai',
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.10,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              decoration: ShapeDecoration(
                color: widget.submitColor,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(15)),
                ),
              ),
              width: MediaQuery.of(context).size.width,
              height: 50,
              child: InkWell(
                highlightColor: Colors.grey[200],
                onTap: () {
                  widget.onConfirm();
                  if (widget.pop != null ? widget.pop! : true) {
                    Navigator.pop(context);
                  }
                },
                child: Center(
                  child: Text(
                    widget.confirmText != null
                        ? widget.confirmText!
                        : "حذف نهائياً",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'almarai',
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.10,
                    ),
                  ),
                ),
              ),
            ),
            Visibility(
              visible: widget.showCancle != null && widget.showCancle!,
              child: SizedBox(
                height: 50,
                child: InkWell(
                  highlightColor: Colors.grey[200],
                  onTap: () {
                    Navigator.of(context).pop();
                  },
                  child: Center(
                    child: Text(
                      widget.cancelText != null
                          ? widget.cancelText!
                          : "إلغاء العملية",
                      style: const TextStyle(
                        color: Color(0xFF068AC8),
                        fontSize: 14,
                        fontFamily: 'almarai',
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.10,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
