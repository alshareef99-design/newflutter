// import 'package:flutter/material.dart';
// import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:intl/intl.dart' as formats;
// import 'package:lsc/Models/requests.dart';
// import 'package:lsc/Pages/Services/comment_item.dart';
// import 'package:lsc/Pages/Services/new_comment_form.dart';
// import 'package:lsc/Tunnels/services_apis.dart';
// import 'package:lsc/Widgets/default_button.dart';
// import 'package:lsc/Widgets/icon_label.dart';
// import 'package:lsc/Widgets/status_item.dart';
// import 'package:lsc/Widgets/text_field_without_icon.dart';
// import 'package:provider/provider.dart';
// import '../../Models/app_colors.dart';
// import '../../Providers/app_localizations.dart';
// import '../../Providers/noti_provider.dart';
// import '../../Providers/ui_provider.dart';
// import '../../Providers/user_provider.dart';
// import '../../Widgets/custom_alert_dialog.dart';

// class ServiceFullItem extends StatefulWidget {
//   final Requests item;

//   const ServiceFullItem({
//     super.key,
//     required this.item,
//   });

//   @override
//   State<ServiceFullItem> createState() => _ServiceFullItemState();
// }

// class _ServiceFullItemState extends State<ServiceFullItem> {
//   @override
//   Widget build(BuildContext context) {
//     final uiProvider = Provider.of<UiProvider>(context);
//     final userProvider =
//         Provider.of<PermissionsProvider>(context, listen: true);
//     final notiProvider =
//         Provider.of<NotificationProvider>(context, listen: false);
//     final localizations = AppLocalizations.of(context)!;
//     final customColors = Theme.of(context).extension<AppColors>()!;
//     return Padding(
//       padding: const EdgeInsets.all(8.0),
//       child: Padding(
//         padding: const EdgeInsets.only(top: 10),
//         child: Directionality(
//           textDirection:
//               uiProvider.isAr ? TextDirection.rtl : TextDirection.ltr,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Directionality(
//                 textDirection:
//                     uiProvider.isAr ? TextDirection.rtl : TextDirection.ltr,
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     SizedBox(
//                       child: GestureDetector(
//                         onTap: () {
//                           Navigator.of(context).pop(false);
//                         },
//                         child: Icon(
//                           PhosphorIcons.x_bold,
//                           color: customColors.primaryText,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(
//                 height: 10,
//               ),
//               Text(
//                 widget.item.customCategoryPath!,
//                 style: TextStyle(
//                   color: customColors.primaryText,
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(
//                 height: 20,
//               ),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   SizedBox(child: StatusItem(state: widget.item.status!)),
//                   const SizedBox(
//                     width: 15,
//                   ),
//                   IconLabel(
//                     text: widget.item.name,
//                     icon: PhosphorIcons.user_circle_fill,
//                     onTap: () {},
//                   ),
//                   const SizedBox(
//                     width: 15,
//                   ),
//                   IconLabel(
//                     text: formats.DateFormat(
//                             'dd-MMM-yyyy', uiProvider.isAr ? 'ar' : 'en')
//                         .format(DateTime.parse(widget.item.creation!)),
//                     icon: PhosphorIcons.calendar,
//                     onTap: () {},
//                   ),
//                 ],
//               ),
//               const SizedBox(
//                 height: 20,
//               ),
//               Text(
//                 localizations.translate("description"),
//                 style: TextStyle(
//                   color: customColors.primaryText,
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(
//                 height: 10,
//               ),
//               Container(
//                 constraints:
//                     const BoxConstraints(maxHeight: 100, minHeight: 50),
//                 child: SingleChildScrollView(
//                   child: Text(
//                     widget.item.description ??
//                         localizations.translate("noDesc"),
//                     style: TextStyle(
//                       color: customColors.primaryText,
//                       fontSize: 14,
//                       fontWeight: FontWeight.w300,
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(
//                 height: 15,
//               ),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     localizations.translate("comments"),
//                     style: TextStyle(
//                       color: customColors.primaryText,
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   SizedBox(
//                     width: 200,
//                     child: DefaultButton(
//                       text: localizations.translate("addNewComment"),
//                       textSize: 12,
//                       btnHeight: 40,
//                       onTap: () async {
//                         var result = await showModalBottomSheet(
//                           context: context,
//                           backgroundColor: customColors.secondaryBG,
//                           elevation: 2,
//                           isScrollControlled: true,
//                           shape: const RoundedRectangleBorder(
//                             side: BorderSide(
//                               width: 0.50,
//                               color: Color(0x14344054),
//                             ),
//                             borderRadius: BorderRadius.only(
//                               topRight: Radius.circular(21),
//                               topLeft: Radius.circular(21),
//                             ),
//                           ),
//                           builder: (BuildContext context) {
//                             return Container(
//                               color: Colors.transparent,
//                               height: MediaQuery.of(context).size.height * .80,
//                               width: MediaQuery.of(context).size.width,
//                               child: NewCommentForm(
//                                 item: widget.item,
//                               ),
//                             );
//                           },
//                         );

//                         if (result != null) {
//                           if (result == true) {
//                             Navigator.of(context).pop(true);
//                             showDialog(
//                               barrierColor: Colors.black26,
//                               context: context,
//                               builder: (cont) {
//                                 return CustomAlertDialog(
//                                   title:
//                                       localizations.translate("successComment"),
//                                   description: "",
//                                   backColor: customColors.secondaryBG,
//                                   height: 180,
//                                   confirmText: localizations.translate("itsOk"),
//                                   submitColor: customColors.secondary,
//                                   textColor: customColors.primaryText,
//                                   pop: true,
//                                   onConfirm: () {},
//                                 );
//                               },
//                             );
//                           } else if (result == false) {
//                           } else {
//                             showDialog(
//                               barrierColor: Colors.black26,
//                               context: context,
//                               builder: (cont) {
//                                 return CustomAlertDialog(
//                                   title: localizations.translate("globalError"),
//                                   description: "",
//                                   backColor: customColors.secondaryBG,
//                                   height: 180,
//                                   confirmText: localizations.translate("itsOk"),
//                                   submitColor: customColors.primary,
//                                   textColor: customColors.primaryText,
//                                   pop: true,
//                                   onConfirm: () {},
//                                 );
//                               },
//                             );
//                           }
//                         }
//                       },
//                       btnColor: customColors.secondary,
//                       paddingBottom: 0,
//                       btnSHColor: customColors.secondaryH,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(
//                 height: 15,
//               ),
//               widget.item.comments.isNotEmpty
//                   ? Expanded(
//                       child: ListView.builder(
//                         scrollDirection: Axis.vertical,
//                         itemCount: widget.item.comments.length,
//                         cacheExtent: 9999,
//                         padding: const EdgeInsets.all(0),
//                         itemBuilder: (BuildContext context, int index) {
//                           return CommentItem(
//                             comment: widget.item.comments[index],
//                           );
//                         },
//                       ),
//                     )
//                   : Expanded(
//                       child: Padding(
//                         padding: const EdgeInsets.all(8.0),
//                         child: Text(
//                           localizations.translate("noComments"),
//                           style: TextStyle(
//                             color: customColors.primaryText,
//                             fontSize: 14,
//                             fontWeight: FontWeight.w300,
//                           ),
//                         ),
//                       ),
//                     ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
