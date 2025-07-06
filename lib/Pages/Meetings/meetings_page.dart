import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:intl/intl.dart' as intl;
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/meeting.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'livekit_call_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class MeetingsPage extends StatefulWidget {
  final AdvancedDrawerController controller;
  const MeetingsPage({super.key, required this.controller});

  @override
  _MeetingsPageState createState() => _MeetingsPageState();
}

class _MeetingsPageState extends State<MeetingsPage> {
  late Future<List<Meeting>> _meetingsFuture;

  @override
  void initState() {
    super.initState();
    _meetingsFuture = _fetchMeetings();
  }

  Future<List<Meeting>> _fetchMeetings() {
    return OtherApis.getMeetings();
  }

  // Wrap a target URL so that the portal endpoint sets the session cookie
  Future<String> _wrapWithRedirector(String routePath) async {
    // routePath is like '/dashboard/rooms/8rgbl2a689'
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    return Uri.https(
      'portal.lsc-sa.net',
      '/api/method/lsc_api.lsc_api.plain_browser.token_to_cookies_redirector',
      {
        'token': token,
        'target_url': routePath.startsWith('/')
            ? routePath
            : '/$routePath', // make sure it begins with '/'
      },
    ).toString();
  }

  void _joinMeeting(String url) async {
    // Normalize: always point to portal domain
    Uri initialUri = Uri.parse(url);
    if (initialUri.host.isEmpty) {
      initialUri = Uri.parse('https://portal.lsc-sa.net$url');
    }

    // Build login URL that redirects back after auth
    final String loginUrl = Uri.https(
      'portal.lsc-sa.net',
      '/sign-in',
      {
        // the React app expects this query-param for post-login redirect
        'redirect-to': initialUri.path,
      },
    ).toString();

    final uri = initialUri;
    String? roomUrl;
    String? token;

    if (uri.scheme.startsWith('ws')) {
      // url itself is the room websocket; token may be in query
      roomUrl = uri.toString();
      token =
          uri.queryParameters['access_token'] ?? uri.queryParameters['token'];
    } else {
      // if the join link encodes params
      roomUrl = uri.queryParameters['url'] ?? uri.queryParameters['room_url'];
      token =
          uri.queryParameters['token'] ?? uri.queryParameters['access_token'];
    }

    // if (roomUrl != null && token != null) {
    //   Navigator.of(context).push(
    //     MaterialPageRoute(
    //       builder: (_) => LiveKitCallPage(roomUrl: roomUrl!, token: token!),
    //     ),
    //   );
    // } else {
    // fallback to webview
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final customColors = Theme.of(ctx).extension<AppColors>()!;
        return Container(
          height: MediaQuery.of(ctx).size.height * 0.9,
          decoration: BoxDecoration(
            color: customColors.primaryBG,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                Expanded(
                  child: Builder(builder: (context) {
                    final webController = WebViewController();

                    webController
                      ..setJavaScriptMode(JavaScriptMode.unrestricted)
                      ..setNavigationDelegate(
                        NavigationDelegate(
                          onPageStarted: (uri) {
                            debugPrint('[WEBVIEW] 🚀 Started loading: $uri');
                          },
                          onProgress: (progress) {
                            // fires 0-100. Good to know page is actually loading.
                            debugPrint('[WEBVIEW] 📈 Progress: $progress%');
                          },
                          onPageFinished: (uri) async {
                            debugPrint('[WEBVIEW] ✅ Finished loading: $uri');
                            // If portal returned /401, push login page
                            if (uri.endsWith('/401')) {
                              debugPrint(
                                  '[WEBVIEW] ⚠️  Received 401 page, loading login.');
                              webController.loadRequest(Uri.parse(loginUrl));
                              return;
                            }
                            // Inspect DOM to see if it's actually empty.
                            try {
                              final html = await webController
                                      .runJavaScriptReturningResult(
                                          "document.body.innerText.length.toString()")
                                  as String?;
                              debugPrint('[WEBVIEW] 📄 DOM text length: $html');
                              if (html != null && int.tryParse(html) == 0) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'Loaded page is empty – check authentication or X-Frame headers.')),
                                  );
                                }
                              }
                            } catch (e) {
                              debugPrint('[WEBVIEW] 🧐 JS eval failed: $e');
                            }
                          },
                          onNavigationRequest: (request) {
                            debugPrint(
                                '[WEBVIEW] ↗️  Navigating to: ${request.url}');
                            return NavigationDecision.navigate;
                          },
                          onWebResourceError: (error) {
                            debugPrint(
                                '[WEBVIEW] 🛑 Error (code ${error.errorCode}) ${error.description}');
                            // Optionally show a simple message in the UI so users aren't looking at a blank sheet.
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      'Failed to load page: ${error.description}')),
                            );
                          },
                        ),
                      )
                      ..loadRequest(
                        initialUri,
                        // headers: await _buildAuthHeaders(),
                      );

                    return WebViewWidget(controller: webController);
                  }),
                ),
              ],
            ),
          ),
        );
      },
    );
    // }
  }

  void _showMeetingPortalAlert(String url) {
    final localizations = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(localizations.translate('meeting_access')),
        content: Text(localizations.translate('meeting_portal_message') ??
            'To join this meeting, you need to access it through the web portal.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
            },
            child: Text(localizations.translate('cancel')),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              // Open the web portal sign-in page
              launchUrl(Uri.parse('https://portal.lsc-sa.net/sign-in'),
                  mode: LaunchMode.externalApplication);
            },
            child: Text(localizations.translate('continue')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;
    final localizations = AppLocalizations.of(context)!;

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
              textDirection:
                  uiProvider.isAr ? TextDirection.ltr : TextDirection.rtl,
              child: Container(
                padding: const EdgeInsets.only(
                    left: 15, right: 15, top: 50, bottom: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        widget.controller.showDrawer();
                      },
                      icon: ValueListenableBuilder<AdvancedDrawerValue>(
                        valueListenable: widget.controller,
                        builder: (_, value, __) {
                          return AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: Semantics(
                              label: 'Menu',
                              onTapHint: 'expand drawer',
                              child: Icon(
                                value.visible ? Icons.clear : Icons.menu,
                                key: ValueKey<bool>(value.visible),
                                color: Colors.white,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        localizations.translate('meetings'),
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontFamily: 'santo',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(0),
                padding: const EdgeInsets.only(bottom: 5),
                decoration: ShapeDecoration(
                  color: customColors.primaryH,
                  shape: const RoundedRectangleBorder(
                    side: BorderSide(width: 0.50, color: Color(0x14344054)),
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(15),
                        topRight: Radius.circular(15)),
                  ),
                ),
                child: FutureBuilder<List<Meeting>>(
                  future: _meetingsFuture,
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
                          child: Text(localizations
                              .translate("no_meetings_scheduled")));
                    }

                    final meetings = snapshot.data!;
                    return ListView.builder(
                      itemCount: meetings.length,
                      itemBuilder: (context, index) {
                        final meeting = meetings[index];
                        final startTime = DateTime.parse(meeting.startTime);
                        final formattedDate =
                            intl.DateFormat('EEE, MMM d, yyyy')
                                .format(startTime);
                        final formattedTime =
                            intl.DateFormat('h:mm a').format(startTime);

                        // API may not return an explicit join_url; fall back to dashboard route
                        final String fallbackUrl =
                            'https://portal.lsc-sa.net/dashboard/rooms/${meeting.name}';
                        final String joinUrl = (meeting.joinUrl == null ||
                                meeting.joinUrl!.isEmpty)
                            ? fallbackUrl
                            : meeting.joinUrl!;
                        const hasJoin = true; // we always have a URL now

                        return GestureDetector(
                          onTap: () => _showMeetingPortalAlert(joinUrl),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: getCardGradient(context),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            margin: const EdgeInsets.symmetric(
                                horizontal: 16.0, vertical: 8.0),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    meeting.subject,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: customColors.primaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '$formattedDate at $formattedTime',
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: customColors.secondaryText,
                                    ),
                                  ),
                                  // const SizedBox(height: 16),
                                  // DefaultButton(
                                  //   text:
                                  //       localizations.translate("join_meeting"),
                                  //   onTap: () => _joinMeeting(joinUrl),
                                  //   btnColor: customColors.success,
                                  //   btnSHColor: Colors.transparent,
                                  // ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
