import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/env_config.dart';

class ResendService {
  static final ResendService _instance = ResendService._();
  factory ResendService() => _instance;
  ResendService._();

  String _apiKey = '';
  String _senderEmail = '';
  String _senderName = 'FitnessCenter Reports';

  // Edge Function proxy config
  static String get _edgeFunctionUrl => '${EnvConfig.supabaseUrl}/functions/v1/send-email';

  /// Configure the Resend client. All values are fetched from app_config:
  /// - apiKey   -> resend_api_key
  /// - senderEmail -> resend_sender_email
  /// - senderName  -> resend_sender_name
  void configure({
    required String apiKey,
    String senderEmail = '',
    String senderName = 'FitnessCenter Reports',
  }) {
    _apiKey = apiKey;
    _senderEmail = senderEmail;
    _senderName = senderName;
  }

  bool get isConfigured => _apiKey.isNotEmpty;
  String get apiKey => _apiKey;
  String get senderEmail => _senderEmail;
  String get senderName => _senderName;
  String get maskedApiKey => _apiKey.isNotEmpty
      ? '${_apiKey.substring(0, 7)}***${_apiKey.substring(_apiKey.length - 4)}'
      : '••••••••';

  /// Send an email through the Supabase Edge Function which proxies to Resend.
  Future<ResendResult> sendEmail({
    required String to,
    required String subject,
    required String htmlBody,
    List<String>? tags,
  }) async {
    if (!isConfigured) {
      return ResendResult(
        success: false,
        error:
            'Resend not configured. Set resend_api_key in app_config or use the Email settings dialog.',
      );
    }

    try {
      final response = await http
          .post(
            Uri.parse(_edgeFunctionUrl),
            headers: {
              'Authorization': 'Bearer ${EnvConfig.supabaseAnonKey}',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'to': to,
              'subject': subject,
              'html': htmlBody,
              'from': _senderEmail,
              'fromName': _senderName,
              'apiKey': _apiKey,
              'tags': tags,
            }),
          )
          .timeout(const Duration(seconds: 30));

      Map<String, dynamic> data;
      try {
        data = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (_) {
        return ResendResult(
          success: false,
          error: 'Invalid response from server (HTTP ${response.statusCode})',
        );
      }

      if (response.statusCode == 200 && data['success'] == true) {
        return ResendResult(success: true, emailId: data['id']?.toString() ?? '');
      }

      final errorMsg = data['error']?.toString() ??
          data['message']?.toString() ??
          'HTTP ${response.statusCode}';
      return ResendResult(success: false, error: errorMsg);
    } catch (e) {
      return ResendResult(
        success: false,
        error: 'Network error: ${e.toString()}',
      );
    }
  }

  String buildSalesReportHtml({required Map<String, dynamic> stats, required String dateRange}) {
    final totalRevenue = (stats['totalRevenue'] as num?)?.toDouble() ?? 0;
    final totalPurchases = stats['totalPurchases'] as int? ?? 0;
    final totalMembers = stats['totalMembers'] as int? ?? 0;
    final activeMembers = stats['activeMembers'] as int? ?? 0;
    final premium = stats['premium'] as int? ?? 0;
    final standard = stats['standard'] as int? ?? 0;
    final casual = stats['casual'] as int? ?? 0;

    return '''
<!DOCTYPE html>
<html>
<head><meta charset="utf-8"></head>
<body style="font-family: 'Segoe UI', Tahoma, sans-serif; background: #06080D; color: #F0F2F5; padding: 40px; margin: 0;">
  <div style="max-width: 600px; margin: 0 auto;">
    <div style="text-align: center; margin-bottom: 32px;">
      <h1 style="font-size: 24px; color: #34D399; letter-spacing: -0.5px; margin: 0;">FitnessCenter Report</h1>
      <p style="color: #9CA3AF; font-size: 12px; margin-top: 6px;">$dateRange</p>
    </div>
    <div style="background: rgba(52,211,153,0.08); border: 1px solid rgba(52,211,153,0.2); border-radius: 12px; padding: 24px; margin-bottom: 16px;">
      <h2 style="color: #34D399; font-size: 14px; margin: 0 0 16px 0; letter-spacing: 0.5px;">FINANCIAL SUMMARY</h2>
      <table style="width: 100%; border-collapse: collapse;">
        <tr><td style="padding: 8px 0; color: #9CA3AF; font-size: 13px;">Total Revenue</td><td style="padding: 8px 0; text-align: right; font-size: 18px; font-weight: 700; color: #34D399;">G\$${totalRevenue.toStringAsFixed(0)}</td></tr>
        <tr><td style="padding: 8px 0; color: #9CA3AF; font-size: 13px;">Transactions</td><td style="padding: 8px 0; text-align: right; font-size: 14px; font-weight: 600; color: #F0F2F5;">$totalPurchases</td></tr>
        <tr><td style="padding: 8px 0; color: #9CA3AF; font-size: 13px;">Avg per Member</td><td style="padding: 8px 0; text-align: right; font-size: 14px; font-weight: 600; color: #F0F2F5;">G\$${totalMembers > 0 ? (totalRevenue / totalMembers).toStringAsFixed(0) : '0'}</td></tr>
      </table>
    </div>
    <div style="background: rgba(96,165,250,0.08); border: 1px solid rgba(96,165,250,0.2); border-radius: 12px; padding: 24px; margin-bottom: 16px;">
      <h2 style="color: #60A5FA; font-size: 14px; margin: 0 0 16px 0; letter-spacing: 0.5px;">MEMBER OVERVIEW</h2>
      <table style="width: 100%; border-collapse: collapse;">
        <tr><td style="padding: 8px 0; color: #9CA3AF; font-size: 13px;">Total Members</td><td style="padding: 8px 0; text-align: right; font-size: 14px; font-weight: 600; color: #F0F2F5;">$totalMembers</td></tr>
        <tr><td style="padding: 8px 0; color: #9CA3AF; font-size: 13px;">Active</td><td style="padding: 8px 0; text-align: right; font-size: 14px; font-weight: 600; color: #34D399;">$activeMembers</td></tr>
        <tr><td style="padding: 8px 0; color: #9CA3AF; font-size: 13px;">Premium / Standard / Casual</td><td style="padding: 8px 0; text-align: right; font-size: 14px; font-weight: 600; color: #F0F2F5;">$premium / $standard / $casual</td></tr>
      </table>
    </div>
    <div style="text-align: center; margin-top: 24px; color: #6B7280; font-size: 10px;">FitnessCenter v1.48</div>
  </div>
</body>
</html>''';
  }

  String buildCustomReportHtml({required String title, required String body}) {
    return '''
<!DOCTYPE html>
<html>
<head><meta charset="utf-8"></head>
<body style="font-family: 'Segoe UI', Tahoma, sans-serif; background: #06080D; color: #F0F2F5; padding: 40px; margin: 0;">
  <div style="max-width: 600px; margin: 0 auto;">
    <div style="text-align: center; margin-bottom: 32px;">
      <h1 style="font-size: 24px; color: #34D399; margin: 0;">$title</h1>
      <p style="color: #9CA3AF; font-size: 12px; margin-top: 6px;">FitnessCenter Report</p>
    </div>
    <div style="background: rgba(52,211,153,0.08); border: 1px solid rgba(52,211,153,0.2); border-radius: 12px; padding: 24px;">
      $body
    </div>
    <div style="text-align: center; margin-top: 24px; color: #6B7280; font-size: 10px;">FitnessCenter v1.48</div>
  </div>
</body>
</html>''';
  }
}

class ResendResult {
  final bool success;
  final String? emailId;
  final String? error;

  ResendResult({required this.success, this.emailId, this.error});
}
