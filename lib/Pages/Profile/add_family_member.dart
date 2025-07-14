import 'package:flutter/material.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Widgets/text_field_without_icon.dart';
import 'package:lsc/Widgets/date_picker.dart';
import 'package:lsc/Widgets/drop_down_items.dart';
import 'package:lsc/Models/drop_down_item.dart';
import 'package:provider/provider.dart';

class AddFamilyMemberPage extends StatefulWidget {
  const AddFamilyMemberPage({super.key});

  @override
  State<AddFamilyMemberPage> createState() => _AddFamilyMemberPageState();
}

class _AddFamilyMemberPageState extends State<AddFamilyMemberPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameArController = TextEditingController();
  final TextEditingController _nameEnController = TextEditingController();
  final TextEditingController _nationalIdController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _nationalityController = TextEditingController();

  String? _relationType;
  String? _nationality;

  final List<DropDownItem> _relationOptions = [
    DropDownItem(id: 'Son', name: 'ابن'),
    DropDownItem(id: 'Daughter', name: 'ابنة'),
    DropDownItem(id: 'Spouse', name: 'زوج/زوجة'),
    DropDownItem(id: 'Father', name: 'أب'),
    DropDownItem(id: 'Mother', name: 'أم'),
  ];

  List<DropDownItem> get _nationalityOptions {
    return [
      DropDownItem(id: 'Saudi', name: 'سعودي'),
      DropDownItem(id: 'Egyptian', name: 'مصري'),
      DropDownItem(id: 'Indian', name: 'هندي'),
      DropDownItem(id: 'Pakistani', name: 'باكستاني'),
      DropDownItem(id: 'Bangladeshi', name: 'بنغلاديشي'),
      DropDownItem(id: 'Filipino', name: 'فلبيني'),
      DropDownItem(id: 'Indonesian', name: 'إندونيسي'),
      DropDownItem(id: 'Jordanian', name: 'أردني'),
      DropDownItem(id: 'Lebanese', name: 'لبناني'),
      DropDownItem(id: 'Moroccan', name: 'مغربي'),
      DropDownItem(id: 'Sudanese', name: 'سوداني'),
      DropDownItem(id: 'Syrian', name: 'سوري'),
      DropDownItem(id: 'Tunisian', name: 'تونسي'),
      DropDownItem(id: 'Yemeni', name: 'يمني'),
      DropDownItem(
          id: 'Other', name: translateCategoryNameString(context, 'أخرى')),
    ];
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _dobController.text = picked.toIso8601String().substring(0, 10);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() ||
        _nationality == null ||
        _nationality!.isEmpty) return;

    final payload = {
      'relation_type': _relationType,
      'name_ar': _nameArController.text.trim(),
      'name_en': _nameEnController.text.trim(),
      'national_id': _nationalIdController.text.trim(),
      'date_of_birth': _dobController.text.trim(),
      'nationality': _nationality ?? '',
    };

    final localizations = AppLocalizations.of(context)!;
    try {
      await OtherApis.upsertFamilyData(payload);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizations.translate('familyMemberAdded'))),
      );
      Navigator.of(context).pop(true); // Return true to indicate success
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;
    final uiProvider = Provider.of<UiProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: customColors.primaryH,
      appBar: AppBar(
        title: Text(
          localizations.translate('addFamilyMember'),
          style: TextStyle(fontFamily: uiProvider.fontFamily),
        ),
        backgroundColor: customColors.secondary, // blue header
        iconTheme: IconThemeData(color: customColors.onPrimary),
        titleTextStyle: TextStyle(
          fontFamily: uiProvider.fontFamily,
          color: customColors.onPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropDownItems(
                  title: localizations.translate('relationType'),
                  items: _relationOptions,
                  initialValue: _relationType ?? '',
                  onChange: (val) {
                    setState(() => _relationType = val);
                  },
                  onSave: (val) {},
                ),
                const SizedBox(height: 10),
                TextFieldWithoutIcon(
                  text: localizations.translate('nameArabic'),
                  controller: _nameArController,
                  onTextChange: (_) {},
                ),
                const SizedBox(height: 10),
                TextFieldWithoutIcon(
                  text: localizations.translate('nameEnglish'),
                  controller: _nameEnController,
                  onTextChange: (_) {},
                ),
                const SizedBox(height: 10),
                TextFieldWithoutIcon(
                  text: localizations.translate('nationalId'),
                  controller: _nationalIdController,
                  onTextChange: (_) {},
                  numbersOnly: true,
                ),
                const SizedBox(height: 10),
                DatePicker(
                    firstDate: DateTime(1900, 1, 1),
                    lastDate: DateTime.now(),
                    controller: _dobController,
                    label: localizations.translate('dateOfBirth')),
                const SizedBox(height: 10),
                DropDownItems(
                  title: localizations.translate('nationality'),
                  items: _nationalityOptions,
                  initialValue: _nationality ?? '',
                  onChange: (val) {
                    setState(() => _nationality = val);
                  },
                  onSave: (_) {},
                ),
                const SizedBox(height: 24),
                Center(
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: customColors.secondary,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      localizations.translate('submit'),
                      style: TextStyle(
                          fontFamily: uiProvider.fontFamily,
                          color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
