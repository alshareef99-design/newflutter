import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/rating.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Tunnels/other_apis.dart';

class RatingDialog extends StatefulWidget {
  final String docName;

  const RatingDialog({super.key, required this.docName});

  @override
  _RatingDialogState createState() => _RatingDialogState();
}

class _RatingDialogState extends State<RatingDialog> {
  late Future<List<RatingItem>> _itemsFuture;
  final Map<String, TextEditingController> _commentControllers = {};
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    for (final controller in _commentControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _itemsFuture = _loadItems();
  }

  Future<List<RatingItem>> _loadItems() async {
    final items = await OtherApis.getRatingItems(widget.docName);
    // Prepare controllers for comments
    for (var item in items) {
      _commentControllers[item.ratingItem] =
          TextEditingController(text: item.comment);
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;
    final localizations = AppLocalizations.of(context)!;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
       insetPadding: EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 12,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FutureBuilder<List<RatingItem>>(
          future: _itemsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Text('Error: \\${snapshot.error}'),
              );
            }

            final items = snapshot.data ?? [];

            return SingleChildScrollView(
              child: Container(
                decoration: BoxDecoration(
                  color: OldLightMode.itemBackgroundG1Opac,
                  borderRadius: BorderRadius.circular(15)
                ),
                padding: EdgeInsets.all(15),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                           /*       Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: customColors.primary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.star_rounded,
                        color: customColors.primary,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      localizations.translate('rate-service'),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),*/
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        localizations.translate('rate-service-description'),
                        textAlign: TextAlign.start,
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ...items.map((item) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              localizations.translate(item.ratingItem) ??
                                  item.ratingItem.replaceAll('_', ' '),
                              style: const TextStyle(fontWeight: FontWeight.w600,fontSize: 18),
                            ),
                          ),
                          const SizedBox(height: 8),
                          RatingBar.builder(
                            initialRating: item.rating,
                            minRating: 1,
                            direction: Axis.horizontal,
                            allowHalfRating: true,
                            itemCount: 5,
                            itemSize: 32,
                            unratedColor: Colors.grey.withOpacity(0.3),
                            glow: false,
                            itemBuilder: (context, _) => Icon(
                              Icons.star_rounded,
                              color: customColors.warning,
                            ),
                            onRatingUpdate: (rating) {
                              setState(() {
                                item.rating = rating;
                              });
                            },
                          ),
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color:Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: customColors.secondaryBG,
                                width: 1,
                              ),
                            ),
                            child: TextField(
                              controller: _commentControllers[item.ratingItem],
                              decoration: InputDecoration(
                                hintText: localizations
                                    .translate('add-comment-optional'),

                                hintStyle: TextStyle(
                                  color:
                                      customColors.secondaryText.withOpacity(0.6),
                                ),

                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                              maxLines: 1,
                              textCapitalization: TextCapitalization.sentences,
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      );
                    }),
                    if (_errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            color: customColors.danger,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _isSubmitting
                                ? null
                                : () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              side: BorderSide(color: customColors.secondaryBG),
                            ),
                            child: Text(
                              localizations.translate('cancel'),
                              style: TextStyle(
                                color: customColors.primaryText,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed:
                                _isSubmitting ? null : () => _submitRating(items),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: customColors.secondary,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isSubmitting
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    localizations.translate('submit'),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _submitRating(List<RatingItem> items) async {
    // Validate that each item has rating selected
    final invalid = items.any((item) => item.rating == 0);
    if (invalid) {
      setState(() {
        _errorMessage =
            AppLocalizations.of(context)!.translate('please-select-rating');
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    // Attach comments from controllers
    for (var item in items) {
      item.comment = _commentControllers[item.ratingItem]?.text ?? "";
    }

    try {
      await OtherApis.submitClientRating(
        ClientRating(docname: widget.docName, ratings: items),
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                AppLocalizations.of(context)!.translate('rating-submitted')),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isSubmitting = false;
        _errorMessage = e.toString();
      });
    }
  }
}
