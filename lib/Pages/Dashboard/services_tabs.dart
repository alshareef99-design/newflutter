import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Pages/SearchServices/service_search_form.dart';
import 'package:lsc/Pages/Services/insert_new_service2.dart';
import 'package:lsc/Pages/SearchServices/transaction_item.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/icon_button.dart';
import 'package:lsc/Widgets/unsubsicribe_view.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../Models/app_colors.dart';
import '../../Models/requests.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/ui_provider.dart';
import '../../Providers/user_provider.dart';
import '../../Tunnels/services_apis.dart';
import '../../Widgets/custom_alert_dialog.dart';
import 'package:lsc/Pages/Services/service_details_page.dart';

class ServicesTabs extends StatefulWidget {
  final bool withSearch;
  final bool withTabs;

  const ServicesTabs(
      {super.key, required this.withSearch, this.withTabs = false});

  @override
  State<ServicesTabs> createState() => ServicesTabsState();
}

class ServicesTabsState extends State<ServicesTabs> {
  int _selectedIndex = 0;
  bool _isLoading = true;
  List<Requests> _requests = [];
  String _error = '';

  late final List<String> _statuses;
  Map<String, dynamic> _searchKeys = {};
  List<String> _transactionTypes = ['all'];
  String _selectedTransactionType = 'all';
  List<Requests> _filteredRequests = [];

  @override
  void initState() {
    super.initState();
    // These statuses should correspond to the values your API expects.
    _statuses = ['New', 'In Progress', 'Done', 'Cancelled'];
    _fetchTransactions(_statuses[_selectedIndex]);
  }

  void _updateFilteredRequests() {
    if (_selectedTransactionType == 'all') {
      _filteredRequests = List.from(_requests);
    } else {
      _filteredRequests = _requests
          .where((req) => req.transactionType == _selectedTransactionType)
          .toList();
    }
    setState(() {});
  }

  Future<void> _fetchTransactions(String status,
      {Map<String, dynamic>? searchKeys}) async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      // Allow explicit statuses from search filters to override the tab status.
      final mergedSearchKeys = <String, dynamic>{
        ...?searchKeys?.cast<String, dynamic>(),
      };
      if (!(mergedSearchKeys.containsKey('statuses') &&
          mergedSearchKeys['statuses'] is List &&
          (mergedSearchKeys['statuses'] as List).isNotEmpty)) {
        mergedSearchKeys['statuses'] = [status];
      }
      final transactions = await ServicesApis.getTransactions(
        searchKeys: mergedSearchKeys,
      );
      setState(() {
        _requests = transactions;
        _transactionTypes = [
          'all',
          ...transactions
              .map((t) => t.transactionType)
              .whereType<String>()
              .toSet()
        ];
        _updateFilteredRequests();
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

  void _onTabChange(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _fetchTransactions(_statuses[index], searchKeys: _searchKeys);
  }

  // Helper to refresh transactions for current tab & search settings
  Future<void> _refreshTransactions() async {
    await _fetchTransactions(
      _statuses[_selectedIndex],
      searchKeys: _searchKeys,
    );
  }

  // Expose a public method so parent widgets can trigger refresh
  Future<void> refresh() => _refreshTransactions();

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: true);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;
    if (!widget.withTabs) return _buildContent(localizations, customColors);
    return Container(
      height: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: !uiProvider.isDarkMode
              ? [
                  OldLightMode.newprimaryBG,
                  OldLightMode.newprimaryBG,
                  customColors.primaryH,
                  // customColors.primaryH
                ]
              : [customColors.primaryH, customColors.secondaryBG],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: !userProvider.isSubscribed
          ? UnsubscribeView()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 10),
                _buildStatusTabs(localizations, customColors),
                const SizedBox(height: 10),
                OrderSearchBar(
                  onTap: () async {
                    final searchResult = await showModalBottomSheet(
                      context: context,
                      useRootNavigator: true,
                      isScrollControlled: true,
                      builder: (_) => ServiceSearchForm(
                        formSate: _searchKeys,
                      ),
                    );
                    if (searchResult != null && searchResult is Map) {
                      _searchKeys = Map<String, dynamic>.from(searchResult);
                      _fetchTransactions(
                        _statuses[_selectedIndex],
                        searchKeys: _searchKeys,
                      );
                    }
                  },
                ),
                const SizedBox(height: 10),
                if (userProvider.isSubscribed)
                  DefaultButtonWithIcon(
                    btnColor: customColors.secondary,
                    btnSHColor: customColors.secondarySh,
                    icon: PhosphorIcons.plus,
                    textColor: Colors.white,
                    text: localizations.translate("newServiceBtn"),
                    onTap: () async {
                      To(InsertNewService());
                      /*  final result = await showModalBottomSheet(
                  context: context,
                  useRootNavigator: true,
                  isScrollControlled: true,
                  backgroundColor: customColors.secondaryBG,
                  builder: (_) => SizedBox(
                    height: MediaQuery.of(context).size.height * 0.85,
                    child: const InsertNewService(),
                  ),
                );
                // Refresh list if a new service was possibly created
                if (result != null) {
                  _fetchTransactions(_statuses[_selectedIndex]);
                }*/
                    },
                  ),
                // _buildActionButtons(context, localizations, customColors, userProvider),
                /*    const SizedBox(height: 2),
          _buildCategoryChips(customColors),*/
                /* const SizedBox(
            height: 16,
          ),*/
                Expanded(
                  child: _buildContent(localizations, customColors),
                ),
              ],
            ),
    );
  }

  Widget _buildActionButtons(
      BuildContext context,
      AppLocalizations localizations,
      AppColors customColors,
      PermissionsProvider userProvider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (userProvider.isSubscribed)
          Expanded(
            child: DefaultButtonWithIcon(
              btnColor: customColors.secondary,
              btnSHColor: customColors.secondarySh,
              icon: PhosphorIcons.plus_circle,
              textColor: Colors.white,
              text: localizations.translate("newServiceBtn"),
              onTap: () async {
                final result = await showModalBottomSheet(
                  context: context,
                  useRootNavigator: true,
                  isScrollControlled: true,
                  backgroundColor: customColors.secondaryBG,
                  builder: (_) => SizedBox(
                    height: MediaQuery.of(context).size.height * 0.85,
                    child: const InsertNewService(),
                  ),
                );
                // Refresh list if a new service was possibly created
                if (result != null) {
                  _fetchTransactions(_statuses[_selectedIndex]);
                }
              },
            ),
          ),
        if (widget.withSearch) ...[
          const SizedBox(width: 10),
          Expanded(
            child: DefaultButtonWithIcon(
              text: localizations.translate("search"),
              textColor: Colors.white,
              btnSHColor: _searchKeys.isNotEmpty
                  ? customColors.primary.withOpacity(0.5)
                  : customColors.secondaryBG.withOpacity(0.5),
              btnColor: customColors.primary,
              icon: PhosphorIcons.magnifying_glass,
              onTap: () async {
                final searchResult = await showModalBottomSheet(
                  context: context,
                  useRootNavigator: true,
                  isScrollControlled: true,
                  builder: (_) => ServiceSearchForm(
                    formSate: _searchKeys,
                  ),
                );
                if (searchResult != null && searchResult is Map) {
                  _searchKeys = Map<String, dynamic>.from(searchResult);
                  _fetchTransactions(
                    _statuses[_selectedIndex],
                    searchKeys: _searchKeys,
                  );
                }
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCategoryChips(AppColors customColors) {
    final localizations = AppLocalizations.of(context)!;
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: _transactionTypes.length,
        itemBuilder: (context, index) {
          final type = _transactionTypes[index];
          final isSelected = type == _selectedTransactionType;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: ChoiceChip(
              label: Text(localizations.translate(type)),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedTransactionType = type;
                    _updateFilteredRequests();
                  });
                }
              },
              backgroundColor: customColors.secondaryBG,
              selectedColor: customColors.primary.withOpacity(0.8),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : customColors.primaryText,
              ),
              checkmarkColor:
                  isSelected ? Colors.white : customColors.primaryText,
              shape: StadiumBorder(
                side: BorderSide(
                  color:
                      isSelected ? customColors.primary : Colors.grey.shade300,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusTabs(
      AppLocalizations localizations, AppColors customColors) {
    // Map status to specific icons and colors
/*    Map<String, IconData> statusIcons = {
      'New': PhosphorIcons.plus_circle_fill,
      'In Progress': PhosphorIcons.hourglass_medium_fill,
      'Done': PhosphorIcons.check_circle_fill,
      'Cancelled': PhosphorIcons.x_circle_fill,
    };*/

    // Status-specific colors with higher contrast

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      child: Row(
        children: _statuses.asMap().entries.map((entry) {
          final index = entry.key;
          final status = entry.value;
          final isSelected = index == _selectedIndex;

          return Expanded(
            child: GestureDetector(
              onTap: () => _onTabChange(index),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3.0),
                padding:
                    const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: isSelected
                      ? customColors.secondary.withOpacity(0.15)
                      : Colors.white,
                  border: Border.all(
                    color: isSelected
                        ? customColors.secondary
                        : Colors.grey.shade300,
                    width: 1.5,
                  ),
                  /*    boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color:
                                ( customColors.secondary)
                                    .withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,*/
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    localizations
                        .translate(status.replaceAll(' ', '_').toLowerCase()),
                    style: TextStyle(
                      color: isSelected
                          ? customColors.secondary
                          : customColors.primaryText,
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildContent(AppLocalizations localizations, AppColors customColors) {
    Widget inner;
    if (_isLoading) {
      inner = const Center(child: CircularProgressIndicator());
    } else if (_error.isNotEmpty) {
      inner = Center(
        child: Text(
          '${localizations.translate("globalError")}: $_error',
          style: TextStyle(color: customColors.danger),
          textAlign: TextAlign.center,
        ),
      );
    } else if (_filteredRequests.isEmpty) {
      inner = Center(
        child: Text(
          localizations.translate("no_requests_found"),
          style: TextStyle(color: customColors.secondaryText, fontSize: 16),
        ),
      );
    } else {
      inner = ListView.builder(
        physics: widget.withTabs
            ? AlwaysScrollableScrollPhysics()
            : const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: _filteredRequests.length,
        padding: const EdgeInsets.only(top: 10, bottom: 10),
        itemBuilder: (context, index) {
          final request = _filteredRequests[index];
          return TransactionItem(
            request: request,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ServiceDetailsPage(request: request),
                ),
              );
            },
          )
              .animate(delay: Duration(milliseconds: 80 * index))
              .fade(duration: 400.ms)
              .slideY(begin: 0.1, curve: Curves.easeOut);
        },
      );
    }

    // Wrap with RefreshIndicator for pull-to-refresh capability
    return RefreshIndicator(
      onRefresh: _refreshTransactions,
      color: customColors.secondary,
      child: inner is ListView
          ? inner
          : ListView(
              physics: widget.withTabs
                  ? const AlwaysScrollableScrollPhysics()
                  : const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              children: [SizedBox(height: 400, child: inner)],
            ),
    );
  }
}

class OrderSearchBar extends StatelessWidget {
  final VoidCallback onTap;
  const OrderSearchBar({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: IgnorePointer(
        ignoring: true,
        child: Row(
          children: [
            // زر الفلترة

            // حقل البحث
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: "searchByRequestNumber".tr,
                  fillColor: Colors.white,
                  filled: true,
                  hintStyle: TextStyle(
                    color: customColors.tertiaryText,
                    fontSize: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16), // ✅ الكورنر
                    borderSide: BorderSide.none, // ✅ بدون خط
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: IconButton(
                icon: const Icon(Icons.tune, color: Colors.blue),
                onPressed: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
