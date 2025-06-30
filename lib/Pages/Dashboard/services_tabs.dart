import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:lsc/Pages/SearchServices/service_search_form.dart';
import 'package:lsc/Pages/Services/insert_new_service.dart';
import 'package:lsc/Pages/SearchServices/transaction_item.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/icon_button.dart';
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

  const ServicesTabs({super.key, required this.withSearch});

  @override
  State<ServicesTabs> createState() => _ServicesTabsState();
}

class _ServicesTabsState extends State<ServicesTabs> {
  int _selectedIndex = 0;
  bool _isLoading = true;
  List<Requests> _requests = [];
  String _error = '';

  late final List<String> _statuses;
  Map<String, dynamic> _searchKeys = {};
  List<String> _transactionTypes = ['All'];
  String _selectedTransactionType = 'All';
  List<Requests> _filteredRequests = [];

  @override
  void initState() {
    super.initState();
    // These statuses should correspond to the values your API expects.
    _statuses = ['New', 'In Progress', 'Done', 'Cancelled'];
    _fetchTransactions(_statuses[_selectedIndex]);
  }

  void _updateFilteredRequests() {
    if (_selectedTransactionType == 'All') {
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
          'All',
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

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: true);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Action Buttons (New Service / Search)
          _buildActionButtons(
              context, localizations, customColors, userProvider),
          const SizedBox(height: 2),
          _buildCategoryChips(customColors),
          const SizedBox(
            height: 16,
          ),
          // Status Tabs
          _buildStatusTabs(localizations, customColors),
          const SizedBox(height: 10),
          // Content (List, Loading, or Error)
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
              label: Text(type),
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
    return GNav(
      selectedIndex: _selectedIndex,
      onTabChange: _onTabChange,
      backgroundColor: Colors.transparent,
      color: customColors.primaryText,
      activeColor: customColors.secondary,
      tabBackgroundColor: customColors.secondary.withOpacity(0.1),
      gap: 8,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      tabs: _statuses
          .map((status) => GButton(
                icon: Icons.article, // Replace with appropriate icons if needed
                text: localizations
                    .translate(status.replaceAll(' ', '_').toLowerCase()),
              ))
          .toList(),
    );
  }

  Widget _buildContent(AppLocalizations localizations, AppColors customColors) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error.isNotEmpty) {
      return Center(
        child: Text(
          '${localizations.translate("globalError")}: $_error',
          style: TextStyle(color: customColors.danger),
          textAlign: TextAlign.center,
        ),
      );
    }
    if (_filteredRequests.isEmpty) {
      return Center(
        child: Text(
          localizations.translate("no_requests_found"),
          style: TextStyle(color: customColors.secondaryText, fontSize: 16),
        ),
      );
    }
    return ListView.builder(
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
}
