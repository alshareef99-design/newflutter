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
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/flip_view.dart';
import 'package:lsc/Widgets/global_container.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart' as formats;

class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: true);
    return Scaffold(
      backgroundColor: Color(0xFFF0F5F9), // Background color
      body: GlobalContainer(
        withColor: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeaderSection(userProvider),
              SizedBox(height: 20),
              SizedBox(height: 20),
              _buildMenuItemsSection(),
              SizedBox(height: 20),
              _buildFooterMenuItemsSection(),
              SizedBox(height: 30),
              _buildLogoutButton(),
              SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection(PermissionsProvider pr) {
    return Container(
      width: double.infinity,
      /* decoration: BoxDecoration(
        color: Color(0xFFE6F0F8),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE0E9F5),
            Color(0xFFF3F7FA),
          ],
        ),
      ),*/

      child: SizedBox(
        height: 320,
        width: double.infinity,
        child: Stack(
          //fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/Images/header_more.png',
              fit: BoxFit.fill,
              width: double.infinity,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 60, 20, 20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    child: Center(
                      child: Text(
                        pr.currentUser!.name![0],
                        style: TextStyle(
                            fontSize: 25, fontWeight: FontWeight.bold),
                      ),
                    ), // Replace with your image asset
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pr.currentUser?.name ?? '',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '${'idNumber'.tr}: ${pr.currentUser?.customIdNumber}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 15),
                ],
              ),
            ),
            Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _buildSubscriptionSection()),
            SizedBox(height: 5),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscriptionSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.all(20),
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
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (user.isSubscribed) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/Images/image_sub.png', // Replace with your icon asset
                  width: 50,
                  height: 50,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'currentSubscription'.tr,
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF8B8B8B),
                      ),
                    ),
                    SizedBox(height: 5),
                    Row(
                      children: [
                        Text(
                          user.currentUserPlan!.subscriptionPlan,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFDAA520),
                          ),
                        ),
                        SizedBox(width: 5),
                        Text(
                          '( ${user.currentUserPlan!.planFees} ر.س/${uiProvider.isAr ? "/ سنة" : "/ Year"} )',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF4A4A4A),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            Divider(
              height: 30,
              color: customColors.hintPrimary,
            ),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: Color(0xFF8B8B8B)),
                SizedBox(width: 5),
                Expanded(
                  child: Text(
                    '${'renewingSubscription'.tr}: ${formats.DateFormat('dd-MM-yyyy', uiProvider.isAr ? 'ar' : 'en').format(user.currentUserPlan!.invoiceEndDate)}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF8B8B8B),
                      overflow: TextOverflow.clip,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    To(AvailablePackages());
                  },
                  child: Text(
                    'viewDetails'.tr,
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF1E90FF),
                    ),
                  ),
                ),
              ],
            ),
          ] else
            DefaultButton(
                text: 'discoverPackages'.tr,
                onTap: () {
                  To(AvailablePackages());
                },
                btnColor: customColors.secondary,
                btnSHColor: Colors.white)
        ],
      ),
    );
  }

  Widget _buildMenuItemsSection() {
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
            title: 'notifications'.tr,
            icon: Icons.notifications_none,
            onTap: () {
              To(NotificationCenter());
            },
          ),
          _buildMenuItem(
            title: 'personalInfo'.tr,
            icon: Icons.person_outline,
            onTap: () {
              To(Profile());
            },
          ),
          _buildMenuItem(
            title: 'previous-invoices'.tr,
            icon: Icons.receipt_long,
            onTap: () {
              To(PreviousInvoices());
            },
          ),
          _buildMenuItem(
            title: 'language'.tr,
            icon: Icons.language,
            leadingIcon: 'assets/Images/ar_logo.png',
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              if (uiProvider.isAr) {
                await prefs.setString('language', 'en');
                uiProvider.changeLanguage(const Locale('en'));
              } else {
                await prefs.setString('language', 'ar');
                uiProvider.changeLanguage(const Locale('ar'));
              }
            },
          ),
        ],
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
            title: 'available-packages'.tr,
            icon: Icons.shield_outlined,
            onTap: () {
              To(AvailablePackages());
            },
          ),
          _buildMenuItem(
            title: 'menuContact'.tr,
            icon: Icons.chat_bubble_outline,
            onTap: () {
              To(ContactUsPage());
            },
          ),
          _buildMenuItem(
            title: 'shorieh_support'.tr,
            icon: Icons.support_agent, // دعم فني
            onTap: () {
              To(ShoriehBotPage());
            },
          ),
          _buildMenuItem(
            title: 'documents'.tr,
            icon: Icons.description, // مستندات
            onTap: () {
              To(Documents());
            },
          ),
          _buildMenuItem(
            title: 'electronic-files'.tr,
            icon: Icons.folder, // ملفات إلكترونية
            onTap: () {
              To(ElectronicDocsPage());
            },
          ),
          _buildMenuItem(
            title: 'power-of-attorney'.tr,
            icon: Icons.gavel, // توكيل
            onTap: () {
              To(PowerOfAttorney());
            },
          ),
          _buildMenuItem(
            title: 'report'.tr,
            icon: Icons.insert_chart_outlined, // تقارير
            onTap: () {
              To(Reports());
            },
          ),
          _buildMenuItem(
            title: 'privacy-policy'.tr,
            icon: Icons.privacy_tip, // سياسة الخصوصية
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
            icon: Icons.rule, // شروط الاستخدام
            onTap: () {
              To(DynamicTermsPage(
                key: const Key('terms-of-use'),
                termName: 'terms_of_use',
                titleKey: 'terms-of-use',
              ));
            },
          ),
          _buildMenuItem(
            title: 'sla'.tr,
            icon: Icons.handshake, // اتفاقية مستوى الخدمة
            onTap: () {
              To(DynamicTermsPage(
                key: const Key('sla'),
                termName: 'sla',
                titleKey: 'sla',
              ));
            },
          ),
          _buildMenuItem(
            title: 'faqs'.tr,
            icon: Icons.help_outline, // أسئلة شائعة
            onTap: () {
              To(DynamicTermsPage(
                key: const Key('faqs'),
                termName: 'faqs',
                titleKey: 'faqs',
              ));
            },
          ),
          _buildMenuItem(
            title: 'terms-and-conditions'.tr,
            icon: Icons.article, // الشروط والأحكام
            onTap: () {
              To(DynamicTermsPage(
                key: const Key('terms-and-conditions'),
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

  Widget _buildLogoutButton() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () async {
          bool? status = await showConfirmSignOutDialog(kContext);
          if (status ?? false) {
            final notiProvider =
                Provider.of<NotificationProvider>(kContext, listen: false);
            notiProvider.resetNotifications();

            user.logout();

            // Navigate to login screen and clear the stack
            Navigator.of(kContext).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginForm()),
              (Route<dynamic> route) => false,
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFFDA5C5B),
          padding: EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 5,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'sign-out'.tr,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 10),
            Icon(Icons.logout),
          ],
        ),
      ),
    );
  }
}
