import 'package:flutter/material.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Widgets/text_field_view_only.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/text_field_without_icon.dart';
import 'package:provider/provider.dart';

class ViewUserData extends StatefulWidget {
  final Map<String, dynamic> callBackValue;
  final Function onUpdate;
  final bool isEditEnabled;

  const ViewUserData({
    super.key,
    required this.callBackValue,
    required this.onUpdate,
    this.isEditEnabled = true,
  });

  @override
  State<ViewUserData> createState() => _ViewUserDataState();
}

class _ViewUserDataState extends State<ViewUserData> {
  bool _isEditMode = false;
  bool _isLoading = false;
  String _error = "";

  late final Map<String, TextEditingController> _controllers;
  late final Map<String, String> _initialValues;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    // These fields can be edited
    final editableFields = {
      'full_name': [
        widget.callBackValue['firstName'] ?? widget.callBackValue['full_name'],
        widget.callBackValue['secondName'] ??
            widget.callBackValue['fatherName'],
        widget.callBackValue['thirdName'] ??
            widget.callBackValue['grandFatherName'],
        widget.callBackValue['lastName'] ?? widget.callBackValue['familyName']
      ].where((part) => part != null).join(' '),
      'email': widget.callBackValue['email'] ?? '',
      'mobile_no': widget.callBackValue['phone'] ?? '',
      'custom_nationality': widget.callBackValue['nationalityDesc'] ??
          widget.callBackValue['custom_nationality'] ??
          widget.callBackValue['nationality'] ??
          '',
    };

    _controllers = {
      for (var entry in editableFields.entries)
        entry.key: TextEditingController(text: entry.value)
    };
    _initialValues = Map.from(editableFields);
  }

  void _handleCancel() {
    // Reset controllers to their initial values
    for (var entry in _controllers.entries) {
      entry.value.text = _initialValues[entry.key]!;
    }
    setState(() {
      _isEditMode = false;
    });
  }

  Future<void> _handleSave() async {
    setState(() {
      _isLoading = true;
      _error = "";
    });

    try {
      final updatedData = {
        for (var entry in _controllers.entries) entry.key: entry.value.text
      };
      await Authorization.updateUserData(updatedData);

      // Refresh parent widget's data
      widget.onUpdate();

      setState(() {
        _isEditMode = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // This data is for display only and is not editable
    final nonEditableData = {
      "idnumber": widget.callBackValue['username'] ?? '',
      "gender": widget.callBackValue['gender'] == 'M' ||
              widget.callBackValue['gender'] == 'Male'
          ? 'Male'
          : 'Female',
      "iqamaNumber": widget.callBackValue['iqamaNumber']?.toString() ??
          widget.callBackValue['PersonId']?.toString() ??
          '',
      "issuePlace": widget.callBackValue['iqamaIssuePlaceDesc'] ??
          widget.callBackValue['idIssuePlace'] ??
          '',
      "issueDateG": widget.callBackValue['iqamaIssueDateG'] ??
          widget.callBackValue['idIssueDateG'] ??
          '',
      "expiryDateG": widget.callBackValue['iqamaExpiryDateG'] ??
          widget.callBackValue['idExpiryDateG'] ??
          '',
      "issueDateH": widget.callBackValue['iqamaIssueDateH'] ??
          widget.callBackValue['idIssueDate'] ??
          '',
      "expiryDateH": widget.callBackValue['iqamaExpiryDateH'] ??
          widget.callBackValue['idExpiryDate'] ??
          '',
      "birthDateG": widget.callBackValue['dateOfBirthG'] ??
          widget.callBackValue['birth_date'] ??
          '',
      "birthDateH": widget.callBackValue['dateOfBirthH'] ?? '',
    };

    final uiProvider = Provider.of<UiProvider>(context);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;
    const double cardMarginBottom = 10;

    Widget getSection(String title, Map<String, dynamic> items) {
      return Container(
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.all(8),
        child: Card(
          elevation: 2,
          color: customColors.tertiaryBG,
          child: Column(
            children: [
              const SizedBox(
                height: 20,
              ),
              Text(
                localizations.translate(title),
                style: TextStyle(
                  color: customColors.primaryText,
                  fontFamily: uiProvider.fontFamily,
                  fontSize: 22,
                ),
              ),
              const SizedBox(
                height: cardMarginBottom,
              ),
              ...items.entries.map(
                (entry) => Container(
                  padding: const EdgeInsets.all(8),
                  margin: const EdgeInsets.only(bottom: cardMarginBottom),
                  child: _isEditMode && entry.value is TextEditingController
                      ? TextFieldWithoutIcon(
                          text: localizations.translate(entry.key),
                          controller: entry.value,
                          onTextChange: (val) {},
                        )
                      : TextFieldViewOnly(
                          text: localizations.translate(entry.key),
                          value: entry.value is TextEditingController
                              ? entry.value.text
                              : entry.value.toString(),
                        ),
                ),
              )
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Stack(
          children: [
            getSection("personalInfo", {..._controllers, ...nonEditableData}),
            if (widget.isEditEnabled)
              Positioned(
                top: 15,
                right: 15,
                child: IconButton(
                  icon: Icon(_isEditMode ? Icons.close : Icons.edit,
                      color: customColors.primaryText),
                  onPressed: () {
                    setState(() {
                      _isEditMode = !_isEditMode;
                      if (!_isEditMode) _handleCancel(); // Reset on cancel
                    });
                  },
                ),
              ),
          ],
        ),
        if (_isEditMode)
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
            child: _isLoading
                ? const CircularProgressIndicator()
                : Column(
                    children: [
                      if (_error.isNotEmpty) ...[
                        Text(_error,
                            style: TextStyle(color: customColors.danger)),
                        const SizedBox(height: 10),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: DefaultButton(
                              text: localizations.translate("cancel"),
                              btnColor: customColors.tertiaryBG,
                              btnSHColor: customColors.secondaryH,
                              onTap: _handleCancel,
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: DefaultButton(
                              text: localizations.translate("save"),
                              btnColor: customColors.success,
                              btnSHColor: customColors.successSh,
                              onTap: _handleSave,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
      ],
    );
  }
}
