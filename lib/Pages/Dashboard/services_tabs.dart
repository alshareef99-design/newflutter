import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:lsc/Pages/SearchServices/service_search_form.dart';
import 'package:lsc/Pages/Services/insert_new_service.dart';
import 'package:lsc/Pages/Services/service_item.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/icon_button.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Models/requests.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/noti_provider.dart';
import '../../Providers/ui_provider.dart';
import '../../Providers/user_provider.dart';
import '../../Tunnels/services_apis.dart';
import '../../Widgets/custom_alert_dialog.dart';

class ServicesTabs extends StatefulWidget {
  final bool withSearch;

  const ServicesTabs({super.key, required this.withSearch});

  @override
  State<ServicesTabs> createState() => _ServicesTabsState();
}

class _ServicesTabsState extends State<ServicesTabs> {
  int _selectedIndex = 0;
  List<Requests> currentItems = [];

  List contents = [];
  List navTabs = [];
  List<Requests> allReqs = [];
  List<Map<String, dynamic>> types = [];
  bool isLoading = false;

  getAllRequests() async {
    setState(() {
      isLoading = true;
    });
    try {
      List<Requests> _allReqs =
          await ServicesApis.getTransactions(searchKeys: searchKeys);

      List<Map<String, dynamic>> _types =
          groupRequestsByTransactionType(_allReqs);
      setState(() {
        isLoading = false;
        allReqs = _allReqs;
        types = _types;
      });
      navTabs.clear();
      contents.clear();
      _types.forEach((tab) {
        navTabs.add(GButton(
          icon: Icons.gavel,
          text: tab["label"],
        ));
        contents.add(Container());
      });
      Map<String, dynamic> a = _types[0];
      List<Requests> target = a["items"];
      setState(() {
        currentItems = target;
      });
    } catch (ex) {
      setState(() {
        isLoading = false;
        allReqs = [];
        types = [];
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getAllRequests();
  }

  List<Map<String, dynamic>> groupRequestsByTransactionType(
      List<Requests> requests) {
    final Map<String, List<Requests>> groupedRequests = {};

    for (var request in requests) {
      final type = request.transactionType;
      if (type != null) {
        if (!groupedRequests.containsKey(type)) {
          groupedRequests[type] = [];
        }
        groupedRequests[type]!.add(request);
      }
    }

    return groupedRequests.entries.map((entry) {
      return {
        'label': entry.key,
        'items': entry.value,
      };
    }).toList();
  }

  Map<dynamic, dynamic> searchKeys = Map();

  @override
  Widget build(BuildContext contextBottomNavigator) {
    final uiProvider = Provider.of<UiProvider>(context);
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: true);
    final notiProvider =
        Provider.of<NotificationProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;
    List<Map<String, dynamic>> localizedGroups = types.map((group) {
      return {
        'label': localizations.translate(group['label']),
        'items': group['items'],
      };
    }).toList();
    return isLoading
        ? Expanded(
            child: Center(
              child: CircularProgressIndicator(
                color: customColors.primaryText,
              ),
            ),
          )
        : Expanded(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          width: MediaQuery.of(context).size.width * .55,
                          height: 50,
                          child: userProvider.isSubscribed
                              ? DefaultButtonWithIcon(
                                  btnColor: customColors.secondary,
                                  btnSHColor: customColors.secondarySh,
                                  icon: PhosphorIcons.plus_circle,
                                  textColor: Colors.white,
                                  text:
                                      localizations.translate("newServiceBtn"),
                                  textSize: 12,
                                  margin: EdgeInsets.all(5),
                                  onTap: () async {
                                    var a = await showModalBottomSheet(
                                      context: context,
                                      backgroundColor: customColors.secondaryBG,
                                      elevation: 2,
                                      isScrollControlled: true,
                                      shape: const RoundedRectangleBorder(
                                        side: BorderSide(
                                          width: 0.50,
                                          color: Color(0x14344054),
                                        ),
                                        borderRadius: BorderRadius.only(
                                          topRight: Radius.circular(21),
                                          topLeft: Radius.circular(21),
                                        ),
                                      ),
                                      builder: (BuildContext context) {
                                        return Container(
                                          color: Colors.transparent,
                                          height: MediaQuery.of(context)
                                                  .size
                                                  .height *
                                              .8,
                                          width:
                                              MediaQuery.of(context).size.width,
                                          child: const InsertNewService(),
                                        );
                                      },
                                    );
                                    if (a != null) {
                                      if (a == true) {
                                        showDialog(
                                          barrierColor: Colors.black26,
                                          context: context,
                                          builder: (cont) {
                                            return CustomAlertDialog(
                                              title: localizations
                                                  .translate("successRequest"),
                                              description: "",
                                              backColor:
                                                  customColors.secondaryBG,
                                              height: 180,
                                              confirmText: localizations
                                                  .translate("itsOk"),
                                              submitColor:
                                                  customColors.secondary,
                                              textColor:
                                                  customColors.primaryText,
                                              pop: true,
                                              onConfirm: () {},
                                            );
                                          },
                                        );
                                        getAllRequests();
                                      } else if (a == false) {
                                        print("no need to reload");
                                      } else {
                                        print(a);
                                        showDialog(
                                          barrierColor: Colors.black26,
                                          context: context,
                                          builder: (cont) {
                                            return CustomAlertDialog(
                                              title: a.toString(),
                                              description: "",
                                              backColor:
                                                  customColors.secondaryBG,
                                              height: 220,
                                              confirmText: localizations
                                                  .translate("itsOk"),
                                              submitColor:
                                                  customColors.secondary,
                                              textColor:
                                                  customColors.primaryText,
                                              pop: true,
                                              onConfirm: () {},
                                            );
                                          },
                                        );
                                      }
                                    } else {
                                      print("no need to reload");
                                    }
                                  },
                                )
                              : SizedBox(),
                        ),
                        widget.withSearch
                            ? SizedBox(
                                width: MediaQuery.of(context).size.width * .35,
                                height: 50,
                                child: DefaultButtonWithIcon(
                                  text: localizations.translate("search"),
                                  textSize: 12,
                                  margin: EdgeInsets.all(5),
                                  btnSHColor: searchKeys.isNotEmpty
                                      ? customColors.successSh
                                      : customColors.secondarySh,
                                  btnColor: searchKeys.isNotEmpty
                                      ? customColors.success
                                      : customColors.secondary,
                                  textColor: Colors.white,
                                  icon: searchKeys.isNotEmpty
                                      ? PhosphorIcons.list
                                      : PhosphorIcons.magnifying_glass,
                                  onTap: () async {
                                    var a = await showModalBottomSheet(
                                      context: context,
                                      backgroundColor: customColors.secondaryBG,
                                      elevation: 2,
                                      isScrollControlled: true,
                                      shape: const RoundedRectangleBorder(
                                        side: BorderSide(
                                          width: 0.50,
                                          color: Color(0x14344054),
                                        ),
                                        borderRadius: BorderRadius.only(
                                          topRight: Radius.circular(21),
                                          topLeft: Radius.circular(21),
                                        ),
                                      ),
                                      builder: (BuildContext context) {
                                        return Container(
                                          color: Colors.transparent,
                                          width:
                                              MediaQuery.of(context).size.width,
                                          child: ServiceSearchForm(
                                            formSate: searchKeys,
                                          ),
                                        );
                                      },
                                    );
                                    if (a != null) {
                                      setState(() {
                                        searchKeys = a;
                                      });
                                      getAllRequests();
                                    }
                                  },
                                ),
                              )
                            : const SizedBox(),
                      ],
                    ),
                    allReqs.isEmpty
                        ? Expanded(
                            child: Center(
                              child: Text(
                                localizations.translate("noData"),
                                style: TextStyle(
                                  color: customColors.primaryText,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w300,
                                ),
                              ),
                            ),
                          )
                        : Expanded(
                            child: contents.isNotEmpty
                                ? ListView.builder(
                                    scrollDirection: Axis.vertical,
                                    itemCount: currentItems.length,
                                    cacheExtent: 9999,
                                    padding: const EdgeInsets.all(0),
                                    itemBuilder:
                                        (BuildContext context, int index) {
                                      return GestureDetector(
                                        onTap: () async {},
                                        child: Card(
                                          elevation: 2,
                                          color: !uiProvider.isDarkMode
                                              ? customColors.tertiaryBG
                                              : customColors.secondaryBG,
                                          child: Container(
                                            width: 260,
                                            padding: const EdgeInsets.all(15),
                                            child: ServiceItem(
                                              item: currentItems[index],
                                              onSuccess: getAllRequests,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  )
                                : const SizedBox(),
                          ),
                  ],
                ),
              ),
              bottomNavigationBar: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: GNav(
                      tabBorder: const Border(top: BorderSide.none),
                      rippleColor: customColors.onPrimary,
                      hoverColor: customColors.onPrimary,
                      gap: 8,
                      activeColor: Colors.white,
                      color: uiProvider.isDarkMode
                          ? customColors.onPrimary
                          : customColors.secondary,
                      iconSize: 24,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 12),
                      duration: const Duration(milliseconds: 400),
                      tabBackgroundColor: customColors.secondary,
                      tabs: [...navTabs],
                      selectedIndex: _selectedIndex,
                      onTabChange: (index) {
                        Map<String, dynamic> a = localizedGroups[index];
                        List<Requests> _taregt = a["items"];
                        setState(() {
                          currentItems = _taregt;
                          _selectedIndex = index;
                        });
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
  }
}
