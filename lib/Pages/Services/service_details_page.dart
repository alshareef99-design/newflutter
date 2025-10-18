import 'package:flutter/material.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/request_comment.dart';
import 'package:lsc/Models/requests.dart';
import 'package:lsc/Pages/Services/comment_item.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Tunnels/services_apis.dart';
import 'package:lsc/Pages/Services/rating_dialog.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Widgets/MyContainer.dart';
import 'package:lsc/Widgets/custom_alert_dialog.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lsc/Widgets/custom_app_bar.dart';
import 'package:lsc/Widgets/global_container.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Services/fcm_comment_socket_service.dart';

class ServiceDetailsPage extends StatefulWidget {
  final Requests request;

  const ServiceDetailsPage({super.key, required this.request});

  @override
  _ServiceDetailsPageState createState() => _ServiceDetailsPageState();
}

class _ServiceDetailsPageState extends State<ServiceDetailsPage> {
  // Stream for real-time comment updates via FCM
  late Stream<List<RequestComment>> _commentsStream;
  final _commentController = TextEditingController();
  bool _isPostingComment = false;
  bool _isReopening = false;
  late Requests _currentRequest;
  final bool _isLoadingComments = true;
  String? _paymentStatus;
  PlatformFile? _attachedFile;
  final ImagePicker _imagePicker = ImagePicker();
  final FCMCommentSocketService _fcmSocket = FCMCommentSocketService();

  @override
  void initState() {
    super.initState();
    _currentRequest = widget.request;
    _loadComments();
    _checkPaymentStatus();
  }

  void _loadComments() {
    // Subscribe to FCM topic for this transaction
    // This will:
    // 1. Fetch initial comments from API
    // 2. Subscribe to FCM topic: "transaction_{id}"
    // 3. Listen for FCM data messages about new comments
    // 4. Auto-fetch updated comments when notified
    setState(() {
      _commentsStream = _fcmSocket.subscribeToTransaction(_currentRequest.name!);
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    // Unsubscribe from FCM topic when leaving the page
    _fcmSocket.unsubscribeFromTransaction(_currentRequest.name!);
    super.dispose();
  }

  Future<void> _checkPaymentStatus() async {
    try {
      final statusResult =
          await OtherApis.getPaymentStatus(_currentRequest.name!);
      if (mounted) {
        setState(() {
          _paymentStatus = statusResult['status'];
        });
      }
    } catch (e) {
      // Handle error silently or show a non-intrusive message
      print("Failed to get payment status: $e");
    }
  }

  Future<void> _postComment() async {
    if (_commentController.text.isEmpty && _attachedFile == null) {
      return;
    }
    setState(() {
      _isPostingComment = true;
    });

    try {
      // Post comment via API ONLY
      // Backend will validate and push to Firebase
      await ServicesApis.createComment(
        _currentRequest.name!,
        _commentController.text,
        file: _attachedFile,
      );
      _commentController.clear();
      _attachedFile = null;
      
      // ✅ DO NOT sync to Firebase here!
      // The backend will push to Firebase after validation
      // The stream will automatically receive the update via socket
      // This ensures proper validation flow: API → Backend → Firebase → All Clients
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to post comment: $e')),
      );
    } finally {
      setState(() {
        _isPostingComment = false;
      });
    }
  }

  Future<void> _reopenRequest() async {
    setState(() {
      _isReopening = true;
    });
    try {
      await ServicesApis.reopenTransaction(_currentRequest.name!);
      // Update the local state to reflect the change
      setState(() {
        _currentRequest.status = 'In Progress'; // This should work now
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request has been reopened.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to reopen request: $e')),
      );
    } finally {
      setState(() {
        _isReopening = false;
      });
    }
  }

  buildButton(VoidCallback onTap ,name ){
    return   Center(
      child: MyContainer(
        padding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
        margin: EdgeInsets.all(5),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: customColors.secondary),
            color: customColors.secondary.withOpacity(0.1)
        ),
        onTap:onTap ,
        child: Text(
          name,
          style: TextStyle(
            color: customColors.secondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;
    final localizations = AppLocalizations.of(context)!;
    final bool canReopen = _currentRequest.status == 'Done' ||
        _currentRequest.status == 'Cancelled';
    const bool canRate = true; // _currentRequest.status == 'Done';
    final bool canRequestRefund = _paymentStatus == 'Paid';

    return Scaffold(
      appBar: CustomAppBar(
        title:  _currentRequest.title ?? "Service Details",
        backgroundColor: customColors.secondary,
        elevation: 2,
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.payment),
          //   tooltip: 'Check Payment Status',
          //   onPressed: () async {
          //     final statusResult =
          //         await OtherApis.getPaymentStatus(_currentRequest.name!);
          //     ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          //       content: Text(
          //           "Payment Status: ${statusResult['status'] ?? 'Unknown'}"),
          //       behavior: SnackBarBehavior.floating,
          //     ));
          //     setState(() {
          //       _paymentStatus = statusResult['status'];
          //     });
          //   },
          // ),
          // if (canRequestRefund)
          //   TextButton(
          //     onPressed: () =>
          //         _showRefundDialog(context, customColors, localizations),
          //     child: Text(
          //       localizations.translate('request-refund'),
          //       style: const TextStyle(
          //         color: Colors.white,
          //         fontWeight: FontWeight.w500,
          //       ),
          //     ),
          //   ),
          if (canRate)
            buildButton(() {
              showDialog(
                context: context,
                builder: (context) =>
                    RatingDialog(docName: _currentRequest.name!),
              );
            }, 'rate-service'.tr),
          if (canReopen && !_isReopening)
            buildButton(_reopenRequest, 'reopen'.tr),
          if (_isReopening)
            const Padding(
              padding: EdgeInsets.only(right: 16.0),
              child: Center(
                  child: SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.0,
                      ))),
            ),
        ],
      ),
      body: GlobalContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailsHeader(localizations, customColors),
            Expanded(
              child: StreamBuilder<List<RequestComment>>(
                stream: _commentsStream,
                builder: (context, snapshot) {
                  print('StreamBuilder state: ${snapshot.connectionState}');
                  print('Has error: ${snapshot.hasError}');
                  print('Has data: ${snapshot.hasData}');
                  if (snapshot.hasData) {
                    print('Data length: ${snapshot.data!.length}');
                  }
                  if (snapshot.hasError) {
                    print('Error: ${snapshot.error}');
                  }
                  
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: customColors.danger,
                            size: 48,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '${localizations.translate("globalError")}: ${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: customColors.danger,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            color: customColors.secondaryText.withOpacity(0.6),
                            size: 48,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            localizations.translate("no_comments_found"),
                            style: TextStyle(
                              color: customColors.secondaryText,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final comments = snapshot.data!;
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0,vertical: 15),
                    physics: const BouncingScrollPhysics(),
                    itemCount: comments.length,
                    itemBuilder: (context, index) {
                      return CommentItem(comment: comments[index]);
                    },
                  );
                },
              ),
            ),
            _buildCommentInputField(),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsHeader(
      AppLocalizations localizations, AppColors customColors) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
    /*    boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],*/
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: OldLightMode.itemBackgroundG1.withOpacity(0.2)),
                gradient: LinearGradient(colors: [
                  OldLightMode.itemBackgroundG1.withOpacity(0.1),
                  OldLightMode.itemBackgroundG2.withOpacity(0.1)
                ])
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [          Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    localizations.translate("details"),
                    style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color:
                      _getStatusColor(_currentRequest.status).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _getStatusColor(_currentRequest.status),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _currentRequest.status ?? "Unknown",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: _getStatusColor(_currentRequest.status),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
                const SizedBox(height: 12),
                Text(
                  _currentRequest.description ?? "No description provided.",
                  style: TextStyle(
                    fontSize: 15,
                    color: customColors.primaryText.withOpacity(0.85),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _currentRequest.customCategoryPath ?? "No description provided.",
                  style: TextStyle(
                    fontSize: 15,
                    color: customColors.primaryText.withOpacity(0.85),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _currentRequest.name.toString(),
                  style: TextStyle(
                    fontSize: 15,
                    color: customColors.primaryText.withOpacity(0.85),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 14,
                          color: customColors.secondaryText,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          widget.request.creation?.split(" ").first ?? "",
                          style: TextStyle(
                            fontSize: 14,
                            color: customColors.secondaryText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    if (_paymentStatus != null)
                      Container(
                        padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _paymentStatus == "Paid"
                              ? Colors.green.withOpacity(0.15)
                              : Colors.orange.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _paymentStatus!,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _paymentStatus == "Paid"
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ),
                      ),
                  ],
                ),
               ],
            ),
          ),
          SizedBox(height: 20,),
          Row(
            children: [
              Text(
                localizations.translate("comments"),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: customColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: StreamBuilder<List<RequestComment>>(
                  stream: _commentsStream,
                  builder: (context, snapshot) {
                    final count = snapshot.hasData ? snapshot.data!.length : 0;
                    return Text(
                      count.toString(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: customColors.primary,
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

  Color _getStatusColor(String? status) {
    if (status == null) return Colors.grey;

    switch (status) {
      case 'Done':
        return Colors.green;
      case 'In Progress':
        return Colors.blue;
      case 'Cancelled':
        return Colors.red;
      case 'New':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  Widget _buildCommentInputField() {
    final customColors = Theme.of(context).extension<AppColors>()!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0)
          .copyWith(bottom: MediaQuery.of(context).padding.bottom + 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, -2),
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_attachedFile != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _attachedFile!.name,
                            style: TextStyle(
                              color: customColors.primaryText,
                              fontSize: 13,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _attachedFile = null;
                            });
                          },
                          child: Icon(
                            Icons.close,
                            size: 18,
                            color: customColors.danger,
                          ),
                        ),
                      ],
                    ),
                  ),
                Container(
                  decoration: BoxDecoration(
                    color:Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: customColors.secondary.withOpacity(0.1),
                      width: 1,
                    ),
                  ),
                  child: TextField(
                    controller: _commentController,
                    decoration: InputDecoration(
                      hintText: "Add a comment...",
                      fillColor: customColors.backgroundF,
                      filled: true,
                      hintStyle: TextStyle(
                        color: customColors.secondaryText.withOpacity(0.6),
                        fontSize: 15,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    minLines: 1,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Attach button
          Container(
            decoration: BoxDecoration(
              color: customColors.secondaryBG,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(Icons.attach_file, color: customColors.primaryText),
              onPressed: _showAttachmentPicker,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: customColors.secondary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: customColors.secondary.withOpacity(0.3),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: _isPostingComment
                ? const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.0,
                      ),
                    ),
                  )
                : IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _postComment,
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAttachmentPicker() async {
    final customColors = Theme.of(context).extension<AppColors>()!;
    final uiProvider = Provider.of<UiProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            // ListTile(
            //   leading: const Icon(Icons.photo_library),
            //   title: Text(localizations.translate("Gallery")),
            //   onTap: () async {
            //     Navigator.of(ctx).pop();
            //     try {
            //       final XFile? picked =
            //           await _imagePicker.pickImage(source: ImageSource.gallery);
            //       if (picked == null) return;

            //       final bytes = await picked.readAsBytes();
            //       final file = PlatformFile(
            //         name: p.basename(picked.path),
            //         path: picked.path,
            //         bytes: bytes,
            //         size: bytes.length,
            //       );

            //       setState(() {
            //         _attachedFile = file;
            //       });
            //     } catch (e) {
            //       ScaffoldMessenger.of(context).showSnackBar(
            //         SnackBar(content: Text("Gallery error: $e")),
            //       );
            //     }
            //   },
            // ),
            ListTile(
              leading: const Icon(Icons.folder_open),
              title: Text(localizations.translate("Files")),
              onTap: () async {
                Navigator.of(ctx).pop();
                try {
                  FilePickerResult? result =
                      await FilePicker.platform.pickFiles(
                    allowMultiple: false,
                    type: FileType.custom,
                    allowedExtensions: [
                      'jpg',
                      'jpeg',
                      'png',
                      'heic',
                      'pdf',
                      'doc',
                      'docx',
                    ],
                  );
                  if (result == null) return;
                  setState(() {
                    _attachedFile = result.files.first;
                  });
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Error: $e")),
                  );
                }
              },
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom)
          ],
        ),
      ),
    );
  }

  void _showRefundDialog(BuildContext context, AppColors customColors,
      AppLocalizations localizations) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return CustomAlertDialog(
          title: localizations.translate('are_you_sure'),
          description: localizations.translate('refund_request_confirmation'),
          backColor: customColors.tertiaryBG,
          textColor: customColors.primaryText,
          confirmText: localizations.translate('yes_request_refund'),
          submitColor: customColors.warning,
          onConfirm: () async {
            try {
              await OtherApis.requestRefund(_currentRequest.name!);
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text("Refund requested successfully."),
                behavior: SnackBarBehavior.floating,
              ));
            } catch (e) {
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text('${localizations.translate("globalError")}: $e'),
                  backgroundColor: customColors.danger,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
        );
      },
    );
  }
}
