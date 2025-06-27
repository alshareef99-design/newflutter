import 'package:flutter/material.dart';
import 'package:lsc/Models/family_member.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/text_field_without_icon.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/ui_provider.dart';

class FamilyDataPage extends StatefulWidget {
  const FamilyDataPage({super.key});

  @override
  _FamilyDataPageState createState() => _FamilyDataPageState();
}

class _FamilyDataPageState extends State<FamilyDataPage> {
  late Future<List<FamilyMember>> _familyFuture;

  @override
  void initState() {
    super.initState();
    _refreshFamilyData();
  }

  void _refreshFamilyData() {
    setState(() {
      _familyFuture = Authorization.getFamilyData();
    });
  }

  void _showAddEditMemberSheet({FamilyMember? member}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) =>
          AddEditFamilyMemberSheet(member: member, onSave: _refreshFamilyData),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.translate('family-data')),
        backgroundColor: customColors.secondary,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddEditMemberSheet(),
          ),
        ],
      ),
      body: FutureBuilder<List<FamilyMember>>(
        future: _familyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
                child: Text(
                    '${localizations.translate("globalError")}: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
                child:
                    Text(localizations.translate("no_family_members_found")));
          }

          final familyMembers = snapshot.data!;
          return ListView.builder(
            itemCount: familyMembers.length,
            itemBuilder: (context, index) {
              final member = familyMembers[index];
              return ListTile(
                title: Text(member.fullName ?? 'N/A'),
                subtitle: Text(
                    '${localizations.translate("relation")}: ${member.relation ?? 'N/A'}'),
                trailing: const Icon(Icons.edit),
                onTap: () => _showAddEditMemberSheet(member: member),
              );
            },
          );
        },
      ),
    );
  }
}

// Bottom sheet for adding/editing a family member
class AddEditFamilyMemberSheet extends StatefulWidget {
  final FamilyMember? member;
  final VoidCallback onSave;

  const AddEditFamilyMemberSheet(
      {super.key, this.member, required this.onSave});

  @override
  _AddEditFamilyMemberSheetState createState() =>
      _AddEditFamilyMemberSheetState();
}

class _AddEditFamilyMemberSheetState extends State<AddEditFamilyMemberSheet> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  late final TextEditingController _fullNameController;
  late final TextEditingController _idNumberController;
  late final TextEditingController _relationController;
  late final TextEditingController _genderController;
  late final TextEditingController _birthDateController;

  @override
  void initState() {
    super.initState();
    _fullNameController =
        TextEditingController(text: widget.member?.fullName ?? '');
    _idNumberController =
        TextEditingController(text: widget.member?.idNumber ?? '');
    _relationController =
        TextEditingController(text: widget.member?.relation ?? '');
    _genderController =
        TextEditingController(text: widget.member?.gender ?? '');
    _birthDateController =
        TextEditingController(text: widget.member?.birthDate ?? '');
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _idNumberController.dispose();
    _relationController.dispose();
    _genderController.dispose();
    _birthDateController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    // No validation for now, just submit
    setState(() {
      _isLoading = true;
    });

    final newMemberData = FamilyMember(
      name: widget.member?.name, // Preserve name if editing
      fullName: _fullNameController.text,
      idNumber: _idNumberController.text,
      relation: _relationController.text,
      gender: _genderController.text,
      birthDate: _birthDateController.text,
    );

    try {
      await Authorization.upsertFamilyData(newMemberData);
      widget.onSave(); // Refresh the list on the previous page
      Navigator.pop(context); // Close the sheet
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFieldWithoutIcon(
                controller: _fullNameController,
                text: localizations.translate('full-name'),
                onTextChange: (_) {}),
            const SizedBox(height: 8),
            TextFieldWithoutIcon(
                controller: _idNumberController,
                text: localizations.translate('id-number'),
                onTextChange: (_) {}),
            const SizedBox(height: 8),
            TextFieldWithoutIcon(
                controller: _relationController,
                text: localizations.translate('relation'),
                onTextChange: (_) {}),
            const SizedBox(height: 8),
            TextFieldWithoutIcon(
                controller: _genderController,
                text: localizations.translate('gender'),
                onTextChange: (_) {}),
            const SizedBox(height: 8),
            TextFieldWithoutIcon(
                controller: _birthDateController,
                text: localizations.translate('birth-date'),
                onTextChange: (_) {}),
            const SizedBox(height: 24),
            _isLoading
                ? const CircularProgressIndicator()
                : DefaultButton(
                    text: localizations.translate('save'),
                    onTap: _submitForm,
                    btnColor: customColors.primary,
                    btnSHColor: customColors.primary.withOpacity(0.5),
                  ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
