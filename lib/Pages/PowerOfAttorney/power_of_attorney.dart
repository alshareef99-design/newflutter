import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:lsc/Models/power_of_attorney_data.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/text_field_without_icon.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/ui_provider.dart';

class PowerOfAttorneyPage extends StatefulWidget {
  final AdvancedDrawerController controller;
  const PowerOfAttorneyPage({super.key, required this.controller});

  @override
  _PowerOfAttorneyPageState createState() => _PowerOfAttorneyPageState();
}

class _PowerOfAttorneyPageState extends State<PowerOfAttorneyPage> {
  late Future<PowerOfAttorneyData?> _poaFuture;
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Define controllers for your form fields
  final Map<String, TextEditingController> _controllers = {
    'attorney_name': TextEditingController(),
    'attorney_id': TextEditingController(),
    'attorney_birth_date': TextEditingController(),
    'attorney_phone': TextEditingController(),
    'attorney_title': TextEditingController(),
    // Add more controllers as needed for the form
  };

  @override
  void initState() {
    super.initState();
    _poaFuture = OtherApis.getPowerOfAttorney();
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _populateForm(PowerOfAttorneyData data) {
    data.fields.forEach((key, value) {
      if (_controllers.containsKey(key)) {
        _controllers[key]!.text = value.toString();
      }
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _isLoading = true;
    });

    final formData =
        _controllers.map((key, controller) => MapEntry(key, controller.text));

    try {
      await OtherApis.createPowerOfAttorney(formData);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Successfully submitted!')),
      );
      // Optionally refresh data
      setState(() {
        _poaFuture = OtherApis.getPowerOfAttorney();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            widget.controller.showDrawer();
          },
        ),
        title: Text(localizations.translate('power-of-attorney')),
        backgroundColor: customColors.secondary,
      ),
      body: FutureBuilder<PowerOfAttorneyData?>(
        future: _poaFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
                child: Text(
                    '${localizations.translate("globalError")}: ${snapshot.error}'));
          }

          // If data exists, populate the form controllers
          if (snapshot.hasData && snapshot.data != null) {
            _populateForm(snapshot.data!);
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ..._buildFormFields(localizations),
                  const SizedBox(height: 24),
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : DefaultButton(
                          text: localizations.translate('submit'),
                          onTap: _submitForm,
                          btnColor: customColors.primary,
                          btnSHColor: customColors.primary.withOpacity(0.5),
                        ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildFormFields(AppLocalizations localizations) {
    // This creates the form fields based on the controllers map.
    // You can customize labels and validation here.
    return _controllers.entries.map((entry) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: TextFieldWithoutIcon(
          controller: entry.value,
          text: localizations.translate(entry.key.replaceAll('_', '-')),
          onTextChange: (value) {
            // No-op, form state is handled by controllers
          },
        ),
      );
    }).toList();
  }
}
