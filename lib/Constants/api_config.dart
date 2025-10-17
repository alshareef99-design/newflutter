/// API Configuration
/// 
/// Centralized configuration for all backend URLs and endpoints.
/// Change these values in one place to update across the entire app.

class ApiConfig {
  // ========== BACKEND CONFIGURATION ==========
  
  /// Main backend domain (Frappe/ERPNext server)
  /// Note: Just the domain, no https:// or trailing slash
  static const String backendDomain = "localhost:1443";
  
  /// Portal domain (for web views and redirects)
  static const String portalDomain = "portal.lsc-sa.net";
  
  /// Support email
  static const String supportEmail = "support@lsc-sa.net";
  
  // ========== BASE URLS ==========
  
  /// Base URL for API calls (with trailing slash)
  static String get apiBaseUrl => "http://$backendDomain/api/method/";
  
  /// Base URL for API calls (without trailing slash)
  static String get apiBaseUrlNoSlash => "http://$backendDomain/api/method";
  
  /// Portal base URL
  static String get portalBaseUrl => "https://$portalDomain";
  
  // ========== FRAPPE API PATHS ==========
  
  /// Frappe resource API path
  static const String frappeResourcePath = "/api/resource";
  
  /// Frappe Issue (Ticket) resource path
  static const String frappeIssuePath = "/api/resource/Issue";
  
  // ========== SPECIFIC ENDPOINTS ==========
  
  /// Nafath callback receiver endpoint (full URL)
  static String get nafathCallbackUrl => 
      "http://$backendDomain/api/method/lsc_api.lsc_api.nafath_callback.receive_callback";
  
  /// Shorieh bot endpoint (full URL)
  static String get shoriehBotUrl => 
      "http://$backendDomain/api/method/lsc_api.lsc_api.shorieh_bot.shorieh_bot";
  
  /// Portal dashboard rooms URL
  static String portalRoomUrl(String roomName) => 
      "$portalBaseUrl/dashboard/rooms/$roomName";
  
  /// Token to cookies redirector endpoint path (without /api/method prefix)
  static String get tokenToCookiesRedirectorPath => 
      "/lsc_api.lsc_api.plain_browser.token_to_cookies_redirector";
  
  // ========== URI BUILDERS ==========
  
  /// Build a URI for API calls
  static Uri buildUri(String path, [Map<String, dynamic>? queryParams]) {
    // For localhost, use Uri.parse with full URL
    if (backendDomain.contains('localhost')) {
      final baseUrl = 'http://$backendDomain/api/method$path';
      final uri = Uri.parse(baseUrl);
      if (queryParams != null && queryParams.isNotEmpty) {
        return uri.replace(queryParameters: queryParams.map((k, v) => MapEntry(k, v.toString())));
      }
      return uri;
    }
    return Uri.https(backendDomain, "/api/method$path", queryParams);
  }
  
  /// Build a URI for Frappe resource API
  static Uri buildFrappeResourceUri(String resourcePath, [Map<String, dynamic>? queryParams]) {
    // For localhost, use Uri.parse with full URL
    if (backendDomain.contains('localhost')) {
      final baseUrl = 'http://$backendDomain$resourcePath';
      final uri = Uri.parse(baseUrl);
      if (queryParams != null && queryParams.isNotEmpty) {
        return uri.replace(queryParameters: queryParams.map((k, v) => MapEntry(k, v.toString())));
      }
      return uri;
    }
    return Uri.https(backendDomain, resourcePath, queryParams);
  }
  
  /// Build a URI for portal
  static Uri buildPortalUri(String path, [Map<String, dynamic>? queryParams]) {
    return Uri.https(portalDomain, path, queryParams);
  }
  
  // ========== ENVIRONMENT HELPERS ==========
  
  /// Check if a domain is the support email domain
  static bool isSupportDomain(String email) {
    return email.contains('@$backendDomain') || 
           email.contains('@lsc-sa.net') || 
           email == 'system';
  }
  
  /// Check if a URL is from the portal
  static bool isPortalUrl(String url) {
    return url.contains(portalDomain);
  }
  
  // ========== CONFIGURATION INFO ==========
  
  /// Get configuration summary for debugging
  static Map<String, String> get configSummary => {
    'backend_domain': backendDomain,
    'portal_domain': portalDomain,
    'api_base_url': apiBaseUrl,
    'portal_base_url': portalBaseUrl,
    'support_email': supportEmail,
  };
  
  /// Print configuration (for debugging)
  static void printConfig() {
    print('========== API CONFIGURATION ==========');
    configSummary.forEach((key, value) {
      print('$key: $value');
    });
    print('=======================================');
  }
}
