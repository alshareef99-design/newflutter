import 'package:flutter/material.dart';
import 'package:lsc/Authentication/login_form.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Helper/NavigationService.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Pages/AvailablePackages/available_packages.dart';
import 'package:lsc/Pages/Contact/contact_us.dart';
import 'package:lsc/Pages/Contract/contract.dart';
import 'package:lsc/Pages/Documents/documents.dart';
import 'package:lsc/Pages/ElectronicDocs/electronic_docs.dart';
import 'package:lsc/Pages/Notifications/notification_center.dart';
import 'package:lsc/Pages/PowerOfAttorney/power_of_attorney.dart';
import 'package:lsc/Pages/PreviousInvoices/paid_invoice_item.dart';
import 'package:lsc/Pages/PreviousInvoices/previous_invoices.dart';
import 'package:lsc/Pages/Profile/profile.dart';
import 'package:lsc/Pages/Reports/reports.dart';
import 'package:lsc/Pages/Services/logout_dialog.dart';
import 'package:lsc/Pages/Terms/dynamic_terms.dart';
import 'package:lsc/Pages/shorieh_bot_page.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Widgets/MyContainer.dart';
import 'package:lsc/Widgets/custom_app_bar.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/flip_view.dart';
import 'package:lsc/Widgets/global_container.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart' as formats;

class LegalDocuments extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF0F5F9), // Background color
      appBar: CustomAppBar(title: 'LegalDocuments'.tr,),
      body: GlobalContainer(
        // withColor: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              _buildFooterMenuItemsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooterMenuItemsSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 2,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildMenuItem(
            title: 'my-contract'.tr,
            icon: Icons.description_outlined,
            onTap: () {
              To(MyContractPage());
            },
          ),
          _buildMenuItem(
            title: 'privacy-policy'.tr,
            icon: Icons.privacy_tip,
            onTap: () {
              To(const DynamicTermsPage(
                key: Key('privacy-policy'),
                termName: 'privacy_policy',
                titleKey: 'privacy-policy',
              ));
            },
          ),
          _buildMenuItem(
            title: 'terms-of-use'.tr,
            icon: Icons.rule,
            onTap: () {
              To(const DynamicTermsPage(
                key: Key('terms-of-use'),
                termName: 'terms_of_use',
                titleKey: 'terms-of-use',
              ));
            },
          ),
          _buildMenuItem(
            title: 'sla'.tr,
            icon: Icons.handshake,
            onTap: () {
              To(const DynamicTermsPage(
                key: Key('sla'),
                termName: 'sla',
                titleKey: 'sla',
              ));
            },
          ),
          _buildMenuItem(
            title: 'faqs'.tr,
            icon: Icons.help_outline,
            onTap: () {
              To(const DynamicTermsPage(
                key: Key('faqs'),
                termName: 'faqs',
                titleKey: 'faqs',
              ));
            },
          ),
          _buildMenuItem(
            title: 'terms-and-conditions'.tr,
            icon: Icons.article, // الشروط والأحكام
            onTap: () {
              To(const DynamicTermsPage(
                key: Key('terms-and-conditions'),
                termName: 'terms_and_conditions',
                titleKey: 'terms-and-conditions',
              ));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    String? leadingIcon,
  }) {
    return MyContainer(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 15.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(7),
                decoration: BoxDecoration(
                    shape: BoxShape.circle, color: OldLightMode.backgroudIcon),
                child: Icon(
                  icon,
                  size: 24,
                  color: OldLightMode.activeIcon,
                ),
              ),
              SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF4A4A4A),
                ),
              ),
            ],
          ),
          Row(
            children: [
              if (leadingIcon != null)
                CircleAvatar(
                  radius: 12,
                  backgroundImage: AssetImage(leadingIcon),
                )
              else
                Container(),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Color(0xFFB0B0B0),
              ),
              SizedBox(width: 10),
            ],
          ),
        ],
      ),
    );
  }


}
