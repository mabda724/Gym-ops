import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/theme.dart';
import '../../core/providers.dart';
import '../../core/models/models.dart';
import '../../core/services/resend_service.dart';
import '../../core/widgets/kpi_card.dart';
import '../../core/widgets/app_table.dart';
import '../../core/widgets/section_header.dart';

class EmailScreen extends ConsumerStatefulWidget {
  const EmailScreen({super.key});

  @override
  ConsumerState<EmailScreen> createState() => _EmailScreenState();
}

class _EmailScreenState extends ConsumerState<EmailScreen> {
  final _resend = ResendService();

  @override
  void initState() {
    super.initState();
    _loadGmailConfig();
  }

  void _loadGmailConfig() async {
    final db = ref.read(supabaseServiceProvider);
    final gmailUser = await db.getConfig('gmail_user');
    final gmailPass = await db.getConfig('gmail_pass');
    final senderName = await db.getConfig('resend_sender_name');
    if (gmailUser.isNotEmpty && gmailPass.isNotEmpty) {
      _resend.configure(
        gmailUser: gmailUser,
        gmailPass: gmailPass,
        senderName: senderName.isNotEmpty ? senderName : 'FitnessCenter Reports',
      );
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final recipientsAsync = ref.watch(emailRecipientsProvider);
    final schedulesAsync = ref.watch(emailSchedulesProvider);
    final logAsync = ref.watch(emailLogProvider);
    final isDark = ref.watch(isDarkProvider);
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightBg;

    return Container(
      color: bgColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: 'Email Reports', icon: Icons.mail_rounded),
            const SizedBox(height: 24),
            // KPI Cards
            Row(
              children: [
                Expanded(child: KpiCard(
                  title: 'Gmail SMTP',
                  value: _resend.isConfigured ? 'Active' : 'Not Set',
                  subtitle: _resend.isConfigured ? _resend.maskedGmailUser : 'Gmail App Password required',
                  color: _resend.isConfigured ? AppColors.accent : AppColors.red,
                  icon: _resend.isConfigured ? Icons.check_circle_rounded : Icons.error_rounded,
                )),
                const SizedBox(width: 12),
                Expanded(child: KpiCard(title: 'Recipients', value: '${(recipientsAsync.valueOrNull ?? []).length}', subtitle: 'active', color: AppColors.blue, icon: Icons.people_rounded)),
                const SizedBox(width: 12),
                Expanded(child: KpiCard(title: 'Schedules', value: '${(schedulesAsync.valueOrNull ?? []).where((s) => s['is_active'] == 1).length}', subtitle: 'automated', color: AppColors.purple, icon: Icons.schedule_rounded)),
                const SizedBox(width: 12),
                Expanded(child: KpiCard(title: 'Sent', value: '${(logAsync.valueOrNull ?? []).length}', subtitle: 'total emails', color: AppColors.warm, icon: Icons.send_rounded)),
              ],
            ),
            const SizedBox(height: 20),
            // Action Buttons
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _ActionChip(icon: Icons.vpn_key_rounded, label: 'Gmail Config', gradient: AppColors.accentGradient, color: AppColors.accent, onTap: () => _showGmailConfigDialog(context, ref)),
                _ActionChip(icon: Icons.person_add_rounded, label: 'Add Recipient', gradient: AppColors.blueGradient, color: AppColors.blue, onTap: () => _showAddRecipientDialog(context, ref)),
                _ActionChip(icon: Icons.schedule_rounded, label: 'Schedule Report', gradient: AppColors.purpleGradient, color: AppColors.purple, onTap: () => _showScheduleReportDialog(context, ref)),
                _ActionChip(icon: Icons.send_rounded, label: 'Send Now', gradient: AppColors.warmGradient, color: AppColors.warm, onTap: () => _showSendNowDialog(context, ref, recipientsAsync.valueOrNull ?? [])),
              ],
            ),
            // Recipients Table
            if ((recipientsAsync.valueOrNull ?? []).isNotEmpty) ...[
              const SizedBox(height: 28),
              SectionHeader(title: 'Recipients', icon: Icons.contact_mail_rounded),
              const SizedBox(height: 16),
              AppTable(
                columns: const [('em', 'Email', 240), ('nm', 'Name', 160), ('rl', 'Role', 140)],
                rows: (recipientsAsync.valueOrNull ?? []).map((r) => [r['email'] ?? '', r['name'] ?? '', r['role_desc'] ?? '']).toList(),
              ),
            ],
            // Schedules Table
            if ((schedulesAsync.valueOrNull ?? []).isNotEmpty) ...[
              const SizedBox(height: 28),
              SectionHeader(title: 'Scheduled Reports', icon: Icons.event_repeat_rounded),
              const SizedBox(height: 16),
              AppTable(
                columns: const [('nm', 'Name', 160), ('frq', 'Frequency', 90), ('rt', 'Report Type', 110), ('hr', 'Time', 80), ('st', 'Status', 70)],
                rows: (schedulesAsync.valueOrNull ?? []).map((s) => <String>[
                  '${s['name'] ?? ''}', '${s['frequency'] ?? ''}', '${s['report_type'] ?? ''}',
                  '${(s['send_hour'] ?? 0).toString().padLeft(2, '0')}:${(s['send_minute'] ?? 0).toString().padLeft(2, '0')}',
                  s['is_active'] == 1 ? 'Active' : 'Paused',
                ]).toList(),
              ),
            ],
            // Email Log
            if ((logAsync.valueOrNull ?? []).isNotEmpty) ...[
              const SizedBox(height: 28),
              SectionHeader(title: 'Email Log', icon: Icons.receipt_long_rounded),
              const SizedBox(height: 16),
              AppTable(
                columns: const [('dt', 'Sent At', 180), ('tp', 'Type', 100), ('em', 'Recipient', 200), ('st', 'Status', 80)],
                rows: (logAsync.valueOrNull ?? []).map((l) => <String>[
                  '${l['sent_at'] ?? ''}',
                  '${l['report_type'] ?? 'sales'}',
                  '${l['recipient_email'] ?? ''}',
                  '${l['status'] ?? 'sent'}',
                ]).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showGmailConfigDialog(BuildContext context, WidgetRef ref) {
    final gmailUserCtrl = TextEditingController(text: _resend.gmailUser);
    final gmailPassCtrl = TextEditingController();
    final senderNameCtrl = TextEditingController(text: _resend.senderName);
    String testResult = '';
    bool testSending = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.email_rounded, color: Colors.white, size: 16)),
            const SizedBox(width: 10),
            Text('Gmail SMTP Configuration', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16)),
          ]),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.blue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: Row(children: [
                    Icon(Icons.info_outline_rounded, size: 14, color: AppColors.blue),
                    const SizedBox(width: 6),
                    Expanded(child: Text('Enable 2FA on Gmail, then generate an App Password at myaccount.google.com/apppasswords', style: GoogleFonts.inter(color: AppColors.blue, fontSize: 11))),
                  ]),
                ),
                const SizedBox(height: 12),
                _label('GMAIL ADDRESS'),
                TextField(controller: gmailUserCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10), hintText: 'you@gmail.com')),
                const SizedBox(height: 10),
                _label('APP PASSWORD (16 chars)'),
                TextField(controller: gmailPassCtrl, obscureText: true, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10), hintText: 'xxxx xxxx xxxx xxxx')),
                const SizedBox(height: 10),
                _label('SENDER NAME'),
                TextField(controller: senderNameCtrl, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
                const SizedBox(height: 12),
                if (testResult.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: (testResult.contains('sent') ? AppColors.accent : AppColors.red).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                    child: Row(children: [
                      Icon(testResult.contains('sent') ? Icons.check_circle : Icons.error_outline, size: 14, color: testResult.contains('sent') ? AppColors.accent : AppColors.red),
                      const SizedBox(width: 6),
                      Expanded(child: Text(testResult, style: GoogleFonts.inter(color: testResult.contains('sent') ? AppColors.accent : AppColors.red, fontSize: 11))),
                    ]),
                  ),
                  const SizedBox(height: 8),
                ],
                OutlinedButton.icon(
                  onPressed: testSending ? null : () async {
                    setDialogState(() { testSending = true; testResult = ''; });
                    final testResend = ResendService();
                    testResend.configure(
                      gmailUser: gmailUserCtrl.text.trim(),
                      gmailPass: gmailPassCtrl.text.trim(),
                      senderName: senderNameCtrl.text.trim(),
                    );
                    final result = await testResend.sendEmail(
                      to: gmailUserCtrl.text.trim(),
                      subject: 'FitnessCenter - Test Email',
                      htmlBody: testResend.buildCustomReportHtml(title: 'Test Email', body: '<p style="color:#F0F2F5;font-size:14px;">If you see this, Gmail SMTP is working!</p>'),
                    );
                    setDialogState(() {
                      testSending = false;
                      testResult = result.success ? 'Test email sent! Check your inbox.' : 'Failed: ${result.error}';
                    });
                  },
                  icon: testSending ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send_rounded, size: 14),
                  label: Text(testSending ? 'Sending...' : 'Send Test Email'),
                ),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final gmailUser = gmailUserCtrl.text.trim();
                final gmailPass = gmailPassCtrl.text.trim();
                final senderName = senderNameCtrl.text.trim();
                _resend.configure(gmailUser: gmailUser, gmailPass: gmailPass, senderName: senderName);
                final db = ref.read(supabaseServiceProvider);
                await db.setConfig('gmail_user', gmailUser);
                await db.setConfig('gmail_pass', gmailPass);
                await db.setConfig('resend_sender_name', senderName);
                if (ctx.mounted) Navigator.pop(ctx);
                setState(() {});
              },
              child: const Text('SAVE'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddRecipientDialog(BuildContext context, WidgetRef ref) {
    final emailCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    String role = 'owner';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(children: [
          Container(width: 32, height: 32, decoration: BoxDecoration(gradient: AppColors.blueGradient, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.person_add_rounded, color: Colors.white, size: 16)),
          const SizedBox(width: 10),
          Text('Add Recipient', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16)),
        ]),
        content: SizedBox(
          width: 400,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            _label('EMAIL'), TextField(controller: emailCtrl, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
            const SizedBox(height: 10),
            _label('NAME'), TextField(controller: nameCtrl, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
            const SizedBox(height: 10),
            _label('ROLE'),
            DropdownButtonFormField<String>(
              value: role,
              items: ['owner', 'admin', 'manager', 'viewer'].map((r) => DropdownMenuItem(value: r, child: Text(r.toUpperCase(), style: const TextStyle(fontSize: 12)))).toList(),
              onChanged: (v) => role = v ?? role,
              decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (emailCtrl.text.trim().isEmpty || nameCtrl.text.trim().isEmpty) return;
              await ref.read(supabaseServiceProvider).addEmailRecipient({
                'email': emailCtrl.text.trim(),
                'name': nameCtrl.text.trim(),
                'role_desc': role,
              });
              refreshEmail(ref);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('ADD'),
          ),
        ],
      ),
    );
  }

  void _showScheduleReportDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    String frequency = 'weekly';
    String reportType = 'sales';
    int sendHour = 8;
    int sendMinute = 0;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.schedule_rounded, color: Colors.white, size: 16)),
            const SizedBox(width: 10),
            Text('Schedule Report', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16)),
          ]),
          content: SizedBox(
            width: 400,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              _label('REPORT NAME'), TextField(controller: nameCtrl, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
              const SizedBox(height: 10),
              _label('FREQUENCY'),
              DropdownButtonFormField<String>(
                value: frequency,
                items: ['daily', 'weekly', 'monthly'].map((f) => DropdownMenuItem(value: f, child: Text(f.toUpperCase(), style: const TextStyle(fontSize: 12)))).toList(),
                onChanged: (v) => setDialogState(() => frequency = v ?? frequency),
                decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
              ),
              const SizedBox(height: 10),
              _label('REPORT TYPE'),
              DropdownButtonFormField<String>(
                value: reportType,
                items: ['sales', 'members', 'financial'].map((t) => DropdownMenuItem(value: t, child: Text(t.toUpperCase(), style: const TextStyle(fontSize: 12)))).toList(),
                onChanged: (v) => setDialogState(() => reportType = v ?? reportType),
                decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
              ),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _label('HOUR'),
                  DropdownButtonFormField<int>(
                    value: sendHour,
                    items: List.generate(24, (i) => DropdownMenuItem(value: i, child: Text(i.toString().padLeft(2, '0'), style: const TextStyle(fontSize: 12)))),
                    onChanged: (v) => setDialogState(() => sendHour = v ?? sendHour),
                    decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                  ),
                ])),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _label('MINUTE'),
                  DropdownButtonFormField<int>(
                    value: sendMinute,
                    items: [0, 15, 30, 45].map((m) => DropdownMenuItem(value: m, child: Text(m.toString().padLeft(2, '0'), style: const TextStyle(fontSize: 12)))).toList(),
                    onChanged: (v) => setDialogState(() => sendMinute = v ?? sendMinute),
                    decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                  ),
                ])),
              ]),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                await ref.read(supabaseServiceProvider).addEmailSchedule({
                  'name': nameCtrl.text.trim(),
                  'frequency': frequency,
                  'report_type': reportType,
                  'send_hour': sendHour,
                  'send_minute': sendMinute,
                });
                refreshEmail(ref);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('CREATE'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSendNowDialog(BuildContext context, WidgetRef ref, List<dynamic> recipients) {
    String reportType = 'sales';
    String recipientEmail = recipients.isNotEmpty ? (recipients[0]['email'] ?? '') : '';
    bool sending = false;
    String resultMsg = '';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(gradient: AppColors.warmGradient, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.send_rounded, color: Colors.white, size: 16)),
            const SizedBox(width: 10),
            Text('Send Report Now', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16)),
          ]),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (!_resend.isConfigured) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                    child: Row(children: [
                      Icon(Icons.error_outline_rounded, size: 14, color: AppColors.red),
                      const SizedBox(width: 6),
                      Expanded(child: Text('Configure Gmail SMTP first!', style: GoogleFonts.inter(color: AppColors.red, fontSize: 11, fontWeight: FontWeight.w600))),
                    ]),
                  ),
                  const SizedBox(height: 12),
                ],
                _label('REPORT TYPE'),
                DropdownButtonFormField<String>(
                  value: reportType,
                  items: ['sales', 'members', 'financial'].map((t) => DropdownMenuItem(value: t, child: Text(t.toUpperCase(), style: const TextStyle(fontSize: 12)))).toList(),
                  onChanged: (v) => setDialogState(() => reportType = v ?? reportType),
                  decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                ),
                const SizedBox(height: 10),
                _label('RECIPIENT'),
                DropdownButtonFormField<String>(
                  value: recipientEmail,
                  items: recipients.map<DropdownMenuItem<String>>((r) => DropdownMenuItem(value: r['email'] ?? '', child: Text('${r['name']} (${r['email']})', style: const TextStyle(fontSize: 11), overflow: TextOverflow.ellipsis))).toList(),
                  onChanged: (v) => setDialogState(() => recipientEmail = v ?? recipientEmail),
                  decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                ),
                if (resultMsg.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: (resultMsg.contains('sent') ? AppColors.accent : AppColors.red).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                    child: Row(children: [
                      Icon(resultMsg.contains('sent') ? Icons.check_circle : Icons.error_outline, size: 14, color: resultMsg.contains('sent') ? AppColors.accent : AppColors.red),
                      const SizedBox(width: 6),
                      Expanded(child: Text(resultMsg, style: GoogleFonts.inter(color: resultMsg.contains('sent') ? AppColors.accent : AppColors.red, fontSize: 11))),
                    ]),
                  ),
                ],
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: (sending || !_resend.isConfigured) ? null : () async {
                if (recipientEmail.isEmpty) return;
                setDialogState(() { sending = true; resultMsg = ''; });

                final db = ref.read(supabaseServiceProvider);
                final stats = await db.getAnalyticsStats();

                String htmlBody;
                String subject;
                switch (reportType) {
                  case 'members':
                    subject = 'FitnessCenter - Members Report';
                    htmlBody = _resend.buildCustomReportHtml(
                      title: 'Members Report',
                      body: '<p style="color:#F0F2F5;font-size:14px;">Total: ${stats['totalMembers']} members<br>Active: ${stats['activeMembers']}<br>Inactive: ${stats['inactiveMembers']}</p>',
                    );
                    break;
                  case 'financial':
                    subject = 'FitnessCenter - Financial Report';
                    htmlBody = _resend.buildCustomReportHtml(
                      title: 'Financial Report',
                      body: '<p style="color:#F0F2F5;font-size:14px;">Revenue: G\$${(stats['totalRevenue'] as double).toStringAsFixed(0)}<br>Transactions: ${stats['totalPurchases']}<br>Avg/Member: G\$${stats['totalMembers'] > 0 ? ((stats['totalRevenue'] as double) / stats['totalMembers']).toStringAsFixed(0) : '0'}</p>',
                    );
                    break;
                  default:
                    subject = 'FitnessCenter - Sales Report';
                    htmlBody = _resend.buildSalesReportHtml(stats: stats, dateRange: 'Report generated ${DateTime.now().toString().substring(0, 16)}');
                }

                final result = await _resend.sendEmail(to: recipientEmail, subject: subject, htmlBody: htmlBody);

                await db.addEmailLog({
                  'report_type': reportType,
                  'recipient_email': recipientEmail,
                  'status': result.success ? 'sent' : 'failed',
                  'sent_at': DateTime.now().toIso8601String(),
                  'subject': subject,
                });
                refreshEmail(ref);

                setDialogState(() {
                  sending = false;
                  resultMsg = result.success ? 'Email sent successfully to $recipientEmail' : 'Failed: ${result.error}';
                });
              },
              child: sending ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('SEND NOW'),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(text, style: GoogleFonts.inter(color: AppColors.darkText3, fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
  );
}

class _ActionChip extends StatefulWidget {
  final IconData icon;
  final String label;
  final LinearGradient gradient;
  final Color color;
  final VoidCallback onTap;
  const _ActionChip({required this.icon, required this.label, required this.gradient, required this.color, required this.onTap});
  @override
  State<_ActionChip> createState() => _ActionChipState();
}

class _ActionChipState extends State<_ActionChip> {
  bool _hovering = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: _hovering ? widget.gradient : null,
            color: _hovering ? null : widget.color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: widget.color.withValues(alpha: _hovering ? 0.6 : 0.3)),
            boxShadow: _hovering ? ([BoxShadow(color: widget.color.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))]) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, color: _hovering ? Colors.white : widget.color, size: 16),
              const SizedBox(width: 8),
              Text(widget.label, style: GoogleFonts.inter(color: _hovering ? Colors.white : widget.color, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
