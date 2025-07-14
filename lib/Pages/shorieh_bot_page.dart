import 'package:flutter/material.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Helper/api_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:provider/provider.dart';

class ShoriehBotPage extends StatefulWidget {
  final AdvancedDrawerController? controller;

  const ShoriehBotPage({super.key, this.controller});

  @override
  State<ShoriehBotPage> createState() => _ShoriehBotPageState();
}

class _ShoriehBotPageState extends State<ShoriehBotPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, String>> _messages = [];
  String? _shoriehId;
  bool _isLoading = false;
  String? _error;
  final String _currentBotResponse = '';
  final bool _isStreaming = false;

  @override
  void initState() {
    super.initState();
    // Add a welcome message when the chat starts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _addWelcomeMessage();
    });
  }

  void _addWelcomeMessage() {
    // setState(() {
    //   _messages.add({
    //     'text': 'Under Saudi Arabian law, legal consultations must be provided by licensed legal professionals. As an AI, I cannot offer legally binding advice. However, I can provide general information on Saudi legal principles if you specify your query within the following framework:\n\n'
    //         '1. Nature of the Issue** (e.g., labor, commercial, family, criminal)\n'
    //         '2. Relevant Laws** (e.g., Saudi Labor Law, Personal Status Law, Anti-Cybercrime Law)\n'
    //         '3. Procedural Guidance** (e.g., steps to file a complaint with the Ministry of Justice or relevant authority)\n\n'
    //         'For actionable legal advice, you must consult a licensed Saudi attorney or accredited legal entity (e.g., the Saudi Ministry of Justice or the Saudi Legal Society).\n\n'
    //         'Please clarify your legal concern for general guidance.',
    //     'sender': 'bot'
    //   });
    // });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String message) async {
    setState(() {
      _isLoading = true;
      _error = null;
      _messages.add({'text': message, 'sender': 'user'});
    });
    _controller.clear();
    try {
      final resp = await _chatWithShorieh(message, _shoriehId);
      if (resp != null && resp['success'] == true) {
        setState(() {
          _messages.add({'text': resp['shorieh_resp'] ?? '', 'sender': 'bot'});
          _shoriehId = resp['shorieh_id'] ?? _shoriehId;
        });
      } else {
        setState(() {
          _error = resp?['message'] ?? 'An error occurred while chatting';
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  Future<Map<String, dynamic>?> _chatWithShorieh(
      String message, String? shoriehId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final url = Uri.parse(
        'https://takamol.lsc-sa.net/api/method/lsc_api.lsc_api.shorieh_bot.shorieh_bot');
    final response = await ApiHelper.post(
      '/lsc_api.lsc_api.shorieh_bot.shorieh_bot',
      body: {'query': message, 'shorieh_id': shoriehId},
    );
    return response;
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;
    final localizations = AppLocalizations.of(context)!;
    final isRTL = Directionality.of(context) == TextDirection.rtl;
    final bool isAR = uiProvider.isAr;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: !uiProvider.isDarkMode
              ? customColors.secondary
              : customColors.tertiaryBG,
        ),
        child: Column(
          children: [
            Directionality(
              textDirection: isAR ? TextDirection.ltr : TextDirection.rtl,
              child: Container(
                padding: const EdgeInsets.only(
                    left: 15, right: 15, top: 50, bottom: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (widget.controller != null)
                      IconButton(
                        onPressed: () => widget.controller!.showDrawer(),
                        icon: ValueListenableBuilder<AdvancedDrawerValue>(
                          valueListenable: widget.controller!,
                          builder: (_, value, __) {
                            return AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: Icon(
                                value.visible ? Icons.clear : Icons.menu,
                                key: ValueKey<bool>(value.visible),
                                color: Colors.white,
                              ),
                            );
                          },
                        ),
                      )
                    else
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          isAR ? Icons.arrow_forward : Icons.arrow_back,
                          color: Colors.white,
                        ),
                      ),
                    Text(
                      localizations.translate('shorieh_support') ??
                          'Shorieh Support',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontFamily: 'santo',
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  ],
                ),
              ),
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: customColors.primaryH,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15),
                  ),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: _messages.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'assets/Images/shorieh.jpeg',
                                    width: 150, // or 300/500 as you like
                                    height: 150,
                                    fit: BoxFit.cover,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    localizations.translate(
                                                'start_conversation') !=
                                            'start_conversation'
                                        ? localizations
                                            .translate('start_conversation')
                                        : 'Start a conversation',
                                    style: TextStyle(
                                      color: customColors.secondaryText,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.all(16),
                              itemCount: _messages.length,
                              itemBuilder: (context, index) {
                                final msg = _messages[index];
                                final isUser = msg['sender'] == 'user';
                                return Align(
                                  alignment: isUser
                                      ? (isRTL
                                          ? Alignment.centerRight
                                          : Alignment.centerRight)
                                      : (isRTL
                                          ? Alignment.centerLeft
                                          : Alignment.centerLeft),
                                  child: Container(
                                    constraints: BoxConstraints(
                                      maxWidth:
                                          MediaQuery.of(context).size.width *
                                              0.75,
                                    ),
                                    margin: EdgeInsets.only(
                                      top: 8,
                                      bottom: 8,
                                      left: isUser
                                          ? (isRTL ? 0 : 48)
                                          : (isRTL ? 48 : 0),
                                      right: isUser
                                          ? (isRTL ? 48 : 0)
                                          : (isRTL ? 0 : 48),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: isUser
                                          ? customColors.secondary
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.05),
                                          blurRadius: 5,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      msg['text'] ?? '',
                                      style: TextStyle(
                                        color: isUser
                                            ? Colors.white
                                            : customColors.primaryText,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    if (_error != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(8.0),
                        color: Colors.red.withOpacity(0.1),
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    Container(
                      color: customColors.primaryH,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      margin: EdgeInsets.only(
                          bottom: MediaQuery.of(context).padding.bottom),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: TextField(
                                controller: _controller,
                                enabled: !_isLoading,
                                decoration: InputDecoration(
                                  hintText: localizations
                                              .translate('type_your_message') !=
                                          'type_your_message'
                                      ? localizations
                                          .translate('type_your_message')
                                      : 'Type your message...',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    borderSide: BorderSide(
                                      color: customColors.secondaryText
                                          .withOpacity(0.2),
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    borderSide: BorderSide(
                                      color: customColors.secondaryText
                                          .withOpacity(0.2),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    borderSide: BorderSide(
                                      color: customColors.secondary,
                                      width: 1.5,
                                    ),
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  isDense: true,
                                  suffixIcon: _isLoading
                                      ? Container(
                                          width: 24,
                                          height: 24,
                                          margin: const EdgeInsets.all(12),
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              customColors.secondary,
                                            ),
                                          ),
                                        )
                                      : null,
                                ),
                                onSubmitted: (val) {
                                  if (val.trim().isNotEmpty && !_isLoading) {
                                    _sendMessage(val.trim());
                                  }
                                },
                                maxLines: 1,
                                textInputAction: TextInputAction.send,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 48,
                            width: 48,
                            child: Material(
                              color: customColors.secondary,
                              borderRadius: BorderRadius.circular(16),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: _isLoading
                                    ? null
                                    : () {
                                        final text = _controller.text.trim();
                                        if (text.isNotEmpty) {
                                          _sendMessage(text);
                                        }
                                      },
                                child: const Center(
                                  child: Icon(
                                    Icons.send,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
