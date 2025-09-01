import 'package:flutter/material.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Pages/Dashboard/services_tabs.dart';
import 'package:lsc/Widgets/custom_app_bar.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'orders'.tr,),
      body: ServicesTabs(withSearch: true,withTabs: true,),
    );
  }
}
