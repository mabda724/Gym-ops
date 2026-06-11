import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/config/theme.dart';
import '../../core/config/constants.dart';
import '../../core/providers.dart';
import '../../core/models/purchase.dart';
import '../../core/models/member.dart';
import '../../core/services/auth_service.dart';
import '../../core/widgets/kpi_card.dart';
import '../../core/widgets/app_table.dart';
import '../../core/widgets/export_bar.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/barcode_scanner.dart';
import '../../core/services/export_service.dart';
import '../../core/widgets/responsive_builder.dart';
import '../../core/widgets/onboarding_overlay.dart';
import '../../core/config/onboarding_data.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/state_widget.dart';

class PurchasesScreen extends ConsumerStatefulWidget {
  const PurchasesScreen({super.key});

  @override
  ConsumerState<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends ConsumerState<PurchasesScreen> {
  final _scanCtrl = TextEditingController();
  String _scanResult = '';
  Color _scanColor = AppColors.darkText3;
  bool _scanFound = false;
  int _selectedIdx = -1;
  String _selectedBranch = 'All Branches';
  bool _showScanner = false;
  final AuthService _authService = authService;

  @override
  void dispose() { _scanCtrl.dispose(); super.dispose(); }

  void _onScan() async {
    final code = _scanCtrl.text.trim();
    if (code.isEmpty) return;
    _scanCtrl.clear();
    final result = await ref.read(supabaseServiceProvider).lookupCode(code);
    if (result != null) {
      if (result['type'] == 'purchase') {
        final Purchase p = result['data'];
        setState(() {
          _scanResult = '${p.barcode}  •  ${p.itemName}  •  G\$${p.amount.toStringAsFixed(2)}';
          _scanColor = AppColors.accent;
          _scanFound = true;
        });
        if (mounted) _showBarcodeLabel(context, p);
      } else if (result['type'] == 'member') {
        final Member m = result['data'];
        setState(() {
          _scanResult = 'MEMBER: ${m.systemId}  •  ${m.fullName}';
          _scanColor = AppColors.blue;
          _scanFound = true;
        });
      }
    } else {
      setState(() {
        _scanResult = 'Not found: "$code"';
        _scanColor = AppColors.red;
        _scanFound = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final purchasesAsync = ref.watch(purchasesProvider);
    final isDark = ref.watch(isDarkProvider);
    
    // RBAC: Use permission-based checks
    String userBranch = currentUser?.branch ?? '';
    bool canViewAllBranches = currentUser?.role == 'super_admin' || currentUser?.role == 'developer';
    bool canViewBranchOnly = currentUser?.role == 'admin' || currentUser?.role == 'receptionist' || currentUser?.role == 'trainer';
    bool canManagePurchases = currentUser?.role == 'admin' || currentUser?.role == 'super_admin' || currentUser?.role == 'developer' || currentUser?.role == 'receptionist';
    
    // Filter branches based on role
    List<String> accessibleBranches = canViewAllBranches 
        ? ['All Branches', ...branches]
        : canViewBranchOnly 
            ? [userBranch]
            : ['All Branches'];
    
    // Auto-select user's branch if not Super Admin
    String effectiveSelectedBranch = _selectedBranch;
    if (canViewBranchOnly && (_selectedBranch == 'All Branches' || !branches.contains(_selectedBranch))) {
      effectiveSelectedBranch = userBranch;
    }

    return OnboardingOverlay(
      tutorial: OnboardingTutorial.purchases,
      autoStart: true,
      child: Stack(
      children: [
        Container(
          color: isDark ? AppColors.darkBg : AppColors.lightBg,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(ResponsiveBuilder.isMobile(context) ? 16 : 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Purchases',
                  icon: Icons.shopping_bag_rounded,
                  trailing: Row(
                    children: [
                      OnboardingHelpButton(tutorial: OnboardingTutorial.purchases),
                      if (canViewAllBranches)
                        _buildBranchFilter(isDark, accessibleBranches),
                      if (canViewBranchOnly)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                          ),
                          child: Row(children: [
                            Icon(Icons.location_on_rounded, size: 14, color: AppColors.accent),
                            const SizedBox(width: 6),
                            Text(userBranch, style: GoogleFonts.inter(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.w600)),
                          ]),
                        ),
                      const SizedBox(width: 8),
                      if (canManagePurchases)
                        _ActionChip(label: '+ New Sale', icon: Icons.add_rounded, color: AppColors.accent, onTap: () => _showNewSaleDialog(context, userBranch)),
                      if (canManagePurchases)
                        const SizedBox(width: 6),
                      if (canManagePurchases)
                        _ActionChip(label: 'Edit', icon: Icons.edit_rounded, color: AppColors.warm, onTap: () {
                          if (_selectedIdx >= 0) _showEditPurchaseDialog(context);
                        }),
                      const SizedBox(width: 6),
                      _ActionChip(label: 'Barcode', icon: Icons.barcode_reader, color: AppColors.blue, onTap: () {
                        if (_selectedIdx >= 0) _showBarcodeLabelForSelected(context);
                      }),
                      const SizedBox(width: 6),
                      _ActionChip(label: 'Services', icon: Icons.miscellaneous_services_rounded, color: AppColors.purple, onTap: () => _showUpsellServicesDialog(context)),
                    ],
                  ),
                ),
            const SizedBox(height: 20),
            purchasesAsync.when(
              data: (List<Purchase> purchases) {
                var filtered = purchases;
                if (effectiveSelectedBranch != 'All Branches') {
                  filtered = purchases.where((p) => p.branch == effectiveSelectedBranch).toList();
                }
                final revenue = filtered.fold<double>(0, (s, p) => s + p.amount);
                final cashCnt = filtered.where((p) => p.paymentMethod == 'cash').length;
                return Column(
                  children: [
                    ResponsiveBuilder(
                      mobile: Column(
                        children: [
                          KpiCard(title: 'Revenue', value: 'G\$${_fmt(revenue)}', subtitle: 'total income', color: AppColors.accent, icon: Icons.attach_money_rounded),
                          const SizedBox(height: 12),
                          KpiCard(title: 'Items Sold', value: '${filtered.length}', subtitle: 'all barcoded', color: AppColors.blue, icon: Icons.inventory_2_rounded),
                          const SizedBox(height: 12),
                          KpiCard(title: 'Cash', value: '$cashCnt', subtitle: 'cash payments', color: AppColors.purple, icon: Icons.payments_rounded),
                          const SizedBox(height: 12),
                          KpiCard(title: 'Card', value: '${filtered.length - cashCnt}', subtitle: 'card payments', color: AppColors.warm, icon: Icons.credit_card_rounded),
                        ],
                      ),
                      tablet: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(child: KpiCard(title: 'Revenue', value: 'G\$${_fmt(revenue)}', subtitle: 'total income', color: AppColors.accent, icon: Icons.attach_money_rounded)),
                              const SizedBox(width: 12),
                              Expanded(child: KpiCard(title: 'Items Sold', value: '${filtered.length}', subtitle: 'all barcoded', color: AppColors.blue, icon: Icons.inventory_2_rounded)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(child: KpiCard(title: 'Cash', value: '$cashCnt', subtitle: 'cash payments', color: AppColors.purple, icon: Icons.payments_rounded)),
                              const SizedBox(width: 12),
                              Expanded(child: KpiCard(title: 'Card', value: '${filtered.length - cashCnt}', subtitle: 'card payments', color: AppColors.warm, icon: Icons.credit_card_rounded)),
                            ],
                          ),
                        ],
                      ),
                      desktop: Row(children: [
                        Expanded(child: KpiCard(title: 'Revenue', value: 'G\$${_fmt(revenue)}', subtitle: 'total income', color: AppColors.accent, icon: Icons.attach_money_rounded)),
                        const SizedBox(width: 12),
                        Expanded(child: KpiCard(title: 'Items Sold', value: '${filtered.length}', subtitle: 'all barcoded', color: AppColors.blue, icon: Icons.inventory_2_rounded)),
                        const SizedBox(width: 12),
                        Expanded(child: KpiCard(title: 'Cash', value: '$cashCnt', subtitle: 'cash payments', color: AppColors.purple, icon: Icons.payments_rounded)),
                        const SizedBox(width: 12),
                        Expanded(child: KpiCard(title: 'Card', value: '${filtered.length - cashCnt}', subtitle: 'card payments', color: AppColors.warm, icon: Icons.credit_card_rounded)),
                      ]),
                    ),
                    const SizedBox(height: 20),
                    _buildScannerPanel(isDark),
                    const SizedBox(height: 20),
                    Row(children: [
                      ExportBar(
                        title: 'Purchases',
                        onExcel: () {
                          final headers = ['Barcode', 'Item', 'Member', 'Seller', 'Category', 'Amount', 'Method', 'Branch', 'Date'];
                          final rows = filtered.map((pr) => [pr.barcode, pr.itemName, pr.memberName, pr.sellerName, pr.category, 'G\$${pr.amount.toStringAsFixed(2)}', pr.paymentMethod, pr.branch, pr.purchasedAt.length > 10 ? pr.purchasedAt.substring(0, 10) : pr.purchasedAt]).toList();
                          ExportService().exportHtml('Purchases Report', headers, rows, subtitle: '${_selectedBranch == "All Branches" ? "All branches" : _selectedBranch}');
                        },
                        onPdf: () {
                          final headers = ['Barcode', 'Item', 'Member', 'Seller', 'Category', 'Amount', 'Method', 'Branch', 'Date'];
                          final rows = filtered.map((pr) => [pr.barcode, pr.itemName, pr.memberName, pr.sellerName, pr.category, 'G\$${pr.amount.toStringAsFixed(2)}', pr.paymentMethod, pr.branch, pr.purchasedAt.length > 10 ? pr.purchasedAt.substring(0, 10) : pr.purchasedAt]).toList();
                          ExportService().exportCsv('Purchases Report', headers, rows);
                        },
                        onHtml: () {
                          final headers = ['Barcode', 'Item', 'Member', 'Seller', 'Category', 'Amount', 'Method', 'Branch', 'Date'];
                          final rows = filtered.map((pr) => [pr.barcode, pr.itemName, pr.memberName, pr.sellerName, pr.category, 'G\$${pr.amount.toStringAsFixed(2)}', pr.paymentMethod, pr.branch, pr.purchasedAt.length > 10 ? pr.purchasedAt.substring(0, 10) : pr.purchasedAt]).toList();
                          ExportService().exportCsv('Purchases Export', headers, rows);
                        },
                      ),
                      const Spacer(),
                      Text('${filtered.length} total records', style: GoogleFonts.inter(color: isDark ? AppColors.darkText3 : AppColors.lightText3, fontSize: 11)),
                    ]),
                    const SizedBox(height: 12),
                    AppTable(
                      columns: const [
                        ('bc', 'Barcode', 120), ('it', 'Item', 160), ('nm', 'Member', 130),
                        ('sl', 'Seller', 120), ('cat', 'Category', 90), ('amt', 'Amount (G\$)', 110),
                        ('pm', 'Method', 80), ('br', 'Branch', 110), ('dt', 'Date', 90), ('tm', 'Time', 75),
                      ],
                      rows: filtered.map((pr) => <String>[
                        pr.barcode, pr.itemName, pr.memberName, pr.sellerName, pr.category,
                        'G\$${pr.amount.toStringAsFixed(2)}',
                        pr.paymentMethod.substring(0, pr.paymentMethod.length > 6 ? 6 : pr.paymentMethod.length),
                        pr.branch,
                        pr.purchasedAt.length > 10 ? pr.purchasedAt.substring(0, 10) : pr.purchasedAt,
                        pr.purchaseTime.length > 8 ? pr.purchaseTime.substring(0, 8) : pr.purchaseTime,
                      ]).toList(),
                      onRowTap: canManagePurchases ? (i) => setState(() => _selectedIdx = i) : null,
                      selectedRow: _selectedIdx,
                    ),
                  ],
                );
              },
              loading: () => const ScreenSkeleton(kpiCount: 4),
              error: (e, _) => StateWidget(
                type: StateType.error,
                message: 'Failed to load purchases',
                onRetry: () => refreshPurchases(ref),
              ),
            ),
          ],
        ),
      ),
      ),
      if (_showScanner)
        BarcodeScannerWidget(
          onScan: (code) {
            _scanCtrl.text = code;
            _onScan();
            setState(() => _showScanner = false);
          },
          onClose: () => setState(() => _showScanner = false),
        ),
    ]),
      ),
    );
  }

  String _fmt(double n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toStringAsFixed(0);
  }

  Widget _buildBranchFilter(bool isDark, List<String> accessibleBranches) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: DropdownButton<String>(
        value: _selectedBranch,
        underline: const SizedBox(),
        isDense: true,
        style: GoogleFonts.inter(color: isDark ? AppColors.darkText : AppColors.lightText, fontSize: 11),
        items: accessibleBranches.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
        onChanged: (v) => setState(() => _selectedBranch = v ?? accessibleBranches.first),
      ),
    );
  }

  // ═══════════════════════════════════════════════════
  // SCANNER PANEL
  // ═══════════════════════════════════════════════════
  Widget _buildScannerPanel(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _scanFound ? AppColors.accent.withValues(alpha: 0.4) : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          width: _scanFound ? 1.5 : 0.5,
        ),
        boxShadow: _scanFound ? AppColors.glowShadow(AppColors.accent) : (isDark ? AppColors.darkShadowSm : AppColors.lightShadowSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(width: 28, height: 28, decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(7)), child: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 14)),
            const SizedBox(width: 10),
            Text('BARCODE SCANNER', style: GoogleFonts.inter(color: isDark ? AppColors.darkText : AppColors.lightText, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
            const SizedBox(width: 8),
            Text('Camera / USB / Manual', style: GoogleFonts.inter(color: isDark ? AppColors.darkText3 : AppColors.lightText3, fontSize: 10)),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            // Camera scan button
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: AppColors.accentGradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: AppColors.glowShadowSm(AppColors.accent),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => setState(() => _showScanner = true),
                  borderRadius: BorderRadius.circular(12),
                  child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 24),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _scanCtrl, onSubmitted: (_) => _onScan(),
                style: GoogleFonts.inter(color: isDark ? AppColors.darkText : AppColors.lightText, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Or type FCP-XXXXXXXX / FC-XXXXXX...',
                  prefixIcon: Icon(Icons.search_rounded, size: 16, color: isDark ? AppColors.darkText3 : AppColors.lightText3),
                  filled: true, fillColor: isDark ? AppColors.darkSurface2 : AppColors.lightSurface2,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.accent, width: 1.5)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                ),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(onPressed: _onScan, style: ElevatedButton.styleFrom(minimumSize: const Size(80, 46)), child: const Text('Find')),
          ]),
          if (_scanResult.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: _scanColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: _scanColor.withValues(alpha: 0.2))),
              child: Row(children: [
                Icon(_scanFound ? Icons.check_circle_rounded : Icons.error_outline_rounded, size: 14, color: _scanColor),
                const SizedBox(width: 8),
                Expanded(child: Text(_scanResult, style: GoogleFonts.inter(color: _scanColor, fontSize: 11, fontWeight: FontWeight.w500))),
              ]),
            ),
          ],
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════
  // NEW SALE DIALOG
  // ═══════════════════════════════════════════════════
  void _showNewSaleDialog(BuildContext context, String defaultBranch) {
    final db = ref.read(supabaseServiceProvider);
    final membersAsync = ref.read(membersProvider).valueOrNull ?? [];
    final activeMembers = membersAsync.where((m) => m.status == 'active').toList();
    final memberNames = ['Walk-in Customer'] + activeMembers.map((m) => '${m.firstName} ${m.lastName}').toList();

    final itemCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '0.00');
    final qtyCtrl = TextEditingController(text: '1');
    final sellerCtrl = TextEditingController(text: ref.read(currentUserProvider)?.fullName ?? '');
    final timeCtrl = TextEditingController(text: DateFormat('HH:mm:ss').format(DateTime.now()));
    String category = 'Supplement';
    String memberName = 'Walk-in Customer';
    String paymentMethod = 'cash';
    final refCtrl = TextEditingController();
    final cardDateCtrl = TextEditingController(text: DateFormat('yyyy-MM-dd').format(DateTime.now()));
    final cardTimeCtrl = TextEditingController(text: DateFormat('HH:mm').format(DateTime.now()));
    String branch = defaultBranch;

    // Pre-generate barcode
    String nextBarcode = '';
    db.nextPurchaseBarcode().then((v) => nextBarcode = v);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.add_shopping_cart_rounded, color: Colors.white, size: 16)),
            const SizedBox(width: 10),
            const Text('New Sale', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ]),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                // Member dropdown
                _label('MEMBER'),
                DropdownButtonFormField<String>(
                  value: memberNames.contains(memberName) ? memberName : memberNames.first,
                  items: memberNames.map((n) => DropdownMenuItem(value: n, child: Text(n, style: const TextStyle(fontSize: 12)))).toList(),
                  onChanged: (v) => setDialogState(() => memberName = v ?? memberName),
                  decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                ),
                const SizedBox(height: 10),
                _label('ITEM NAME'),
                TextField(controller: itemCtrl, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
                const SizedBox(height: 10),
                _label('CATEGORY'),
                DropdownButtonFormField<String>(
                  value: category,
                  items: ['Supplement', 'Gear', 'Refreshment', 'Apparel', 'Other'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setDialogState(() => category = v ?? category),
                  decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                ),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _label('UNIT PRICE (G\$)'),
                    TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
                  ])),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _label('QUANTITY'),
                    TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
                  ])),
                ]),
                const SizedBox(height: 10),
                _label('SELLER / STAFF'),
                TextField(controller: sellerCtrl, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _label('TIME'),
                    TextField(controller: timeCtrl, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
                  ])),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _label('BRANCH'),
                    DropdownButtonFormField<String>(
                      value: branch,
                      items: branches.map((b) => DropdownMenuItem(value: b, child: Text(b, style: const TextStyle(fontSize: 11)))).toList(),
                      onChanged: (v) => setDialogState(() => branch = v ?? branch),
                      decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                    ),
                  ])),
                ]),
                const SizedBox(height: 12),
                // Payment method
                _label('PAYMENT METHOD'),
                Row(children: [
                  Radio<String>(value: 'cash', groupValue: paymentMethod, onChanged: (v) => setDialogState(() => paymentMethod = v!), activeColor: AppColors.accent),
                  const Text('Cash', style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 16),
                  Radio<String>(value: 'credit_card', groupValue: paymentMethod, onChanged: (v) => setDialogState(() => paymentMethod = v!), activeColor: AppColors.accent),
                  const Text('Credit Card', style: TextStyle(fontSize: 12)),
                ]),
                if (paymentMethod == 'credit_card') ...[
                  _label('REFERENCE NUMBER'),
                  TextField(controller: refCtrl, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _label('CARD DATE'),
                      TextField(controller: cardDateCtrl, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
                    ])),
                    const SizedBox(width: 10),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _label('CARD TIME'),
                      TextField(controller: cardTimeCtrl, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
                    ])),
                  ]),
                ],
                const SizedBox(height: 12),
                // Total
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: priceCtrl,
                  builder: (_, p, __) {
                    final price = double.tryParse(p.text) ?? 0;
                    final qty = int.tryParse(qtyCtrl.text) ?? 1;
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                      child: Row(children: [
                        const Text('Total:', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        const Spacer(),
                        Text('G\$${(price * qty).toStringAsFixed(2)}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.accent)),
                      ]),
                    );
                  },
                ),
                const SizedBox(height: 8),
                Text('Next Barcode: $nextBarcode', style: GoogleFonts.inter(color: AppColors.accent, fontSize: 10, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (itemCtrl.text.trim().isEmpty) return;
                final price = double.tryParse(priceCtrl.text) ?? 0;
                final qty = int.tryParse(qtyCtrl.text) ?? 1;
                final bc = nextBarcode.isNotEmpty ? nextBarcode : await db.nextPurchaseBarcode();
                final now = DateTime.now().toIso8601String();
                final memberId = memberName == 'Walk-in Customer' ? '' : activeMembers.firstWhere((m) => '${m.firstName} ${m.lastName}' == memberName, orElse: () => activeMembers.first).id;

                await db.add('purchases', {
                  'id': DateTime.now().millisecondsSinceEpoch.toString(),
                  'member_id': memberId, 'member_name': memberName == 'Walk-in Customer' ? 'Walk-in' : memberName,
                  'item_name': itemCtrl.text.trim(), 'category': category, 'amount': price * qty,
                  'quantity': qty, 'branch': branch, 'purchased_at': now,
                  'payment_method': paymentMethod, 'barcode': bc,
                  'seller_name': sellerCtrl.text.trim(), 'purchase_time': timeCtrl.text.trim(),
                });

                // Record payment
                await db.add('payments', {
                  'id': DateTime.now().millisecondsSinceEpoch.toString(),
                  'purchase_id': '', 'member_id': memberId, 'member_name': memberName == 'Walk-in Customer' ? 'Walk-in' : memberName,
                  'payment_method': paymentMethod, 'amount': price * qty, 'currency': 'GYD',
                  'ref_number': refCtrl.text.trim(), 'card_date': cardDateCtrl.text.trim(),
                  'card_time': cardTimeCtrl.text.trim(), 'status': 'completed',
                  'branch': branch, 'created_at': now,
                });

                ref.read(supabaseServiceProvider).audit(ref.read(currentUserProvider)!.id, 'purchase_create', '$bc: ${itemCtrl.text} x$qty');
                refreshPurchases(ref);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('RECORD SALE'),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════
  // EDIT PURCHASE DIALOG
  // ═══════════════════════════════════════════════════
  void _showEditPurchaseDialog(BuildContext context) {
    final purchases = ref.read(purchasesProvider).valueOrNull ?? [];
    if (_selectedIdx < 0 || _selectedIdx >= purchases.length) return;
    final pr = purchases[_selectedIdx];
    final db = ref.read(supabaseServiceProvider);

    final itemCtrl = TextEditingController(text: pr.itemName);
    final priceCtrl = TextEditingController(text: (pr.amount / pr.quantity).toStringAsFixed(2));
    final qtyCtrl = TextEditingController(text: pr.quantity.toString());
    final sellerCtrl = TextEditingController(text: pr.sellerName);
    final timeCtrl = TextEditingController(text: pr.purchaseTime);
    String category = pr.category;
    String paymentMethod = pr.paymentMethod;
    String branch = pr.branch;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(gradient: AppColors.warmGradient, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.edit_rounded, color: Colors.white, size: 16)),
            const SizedBox(width: 10),
            Expanded(child: Text('Edit: ${pr.barcode}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14))),
          ]),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: Row(children: [const Icon(Icons.barcode_reader, size: 12, color: AppColors.accent), const SizedBox(width: 6), Text('Barcode: ${pr.barcode} (cannot change)', style: GoogleFonts.inter(color: AppColors.accent, fontSize: 10, fontWeight: FontWeight.w600))]),
                ),
                const SizedBox(height: 12),
                _label('ITEM NAME'), TextField(controller: itemCtrl, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
                const SizedBox(height: 10),
                _label('CATEGORY'),
                DropdownButtonFormField<String>(value: category, items: ['Supplement', 'Gear', 'Refreshment', 'Apparel', 'Other'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), onChanged: (v) => setDialogState(() => category = v ?? category), decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('UNIT PRICE (G\$)'), TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)))])),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('QUANTITY'), TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)))])),
                ]),
                const SizedBox(height: 10),
                _label('SELLER'), TextField(controller: sellerCtrl, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('TIME'), TextField(controller: timeCtrl, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)))])),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('BRANCH'), DropdownButtonFormField<String>(value: branch, items: branches.map((b) => DropdownMenuItem(value: b, child: Text(b, style: const TextStyle(fontSize: 11)))).toList(), onChanged: (v) => setDialogState(() => branch = v ?? branch), decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)))])),
                ]),
                const SizedBox(height: 10),
                _label('PAYMENT METHOD'),
                Row(children: [
                  Radio<String>(value: 'cash', groupValue: paymentMethod, onChanged: (v) => setDialogState(() => paymentMethod = v!), activeColor: AppColors.accent),
                  const Text('Cash', style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 16),
                  Radio<String>(value: 'credit_card', groupValue: paymentMethod, onChanged: (v) => setDialogState(() => paymentMethod = v!), activeColor: AppColors.accent),
                  const Text('Credit Card', style: TextStyle(fontSize: 12)),
                ]),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final price = double.tryParse(priceCtrl.text) ?? 0;
                final qty = int.tryParse(qtyCtrl.text) ?? 1;
                db.upd('purchases', {
                  'item_name': itemCtrl.text.trim(), 'category': category, 'amount': price * qty,
                  'quantity': qty, 'seller_name': sellerCtrl.text.trim(), 'purchase_time': timeCtrl.text.trim(),
                  'branch': branch, 'payment_method': paymentMethod,
                }, pr.id);
                refreshPurchases(ref);
                Navigator.pop(ctx);
              },
              child: const Text('SAVE CHANGES'),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════
  // BARCODE LABEL DIALOG
  // ═══════════════════════════════════════════════════
  void _showBarcodeLabelForSelected(BuildContext context) {
    final purchases = ref.read(purchasesProvider).valueOrNull ?? [];
    if (_selectedIdx < 0 || _selectedIdx >= purchases.length) return;
    _showBarcodeLabel(context, purchases[_selectedIdx]);
  }

  void _showBarcodeLabel(BuildContext context, Purchase pr) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        child: Container(
          width: 420,
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Container(width: 28, height: 28, decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(7)), child: const Icon(Icons.barcode_reader, color: Colors.white, size: 14)),
              const SizedBox(width: 10),
              Text('ITEM BARCODE LABEL', style: GoogleFonts.inter(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
            ]),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.2))),
              child: Column(children: [
                _infoRow('Barcode', pr.barcode), _infoRow('Item', pr.itemName), _infoRow('Category', pr.category),
                _infoRow('Amount', 'G\$${pr.amount.toStringAsFixed(2)}'), _infoRow('Qty', '${pr.quantity}'),
                _infoRow('Member', pr.memberName.isEmpty ? 'Walk-in' : pr.memberName),
                _infoRow('Seller', pr.sellerName.isEmpty ? '---' : pr.sellerName),
                _infoRow('Date', pr.purchasedAt.length > 10 ? pr.purchasedAt.substring(0, 10) : pr.purchasedAt),
                _infoRow('Time', pr.purchaseTime), _infoRow('Branch', pr.branch),
              ]),
            ),
            const SizedBox(height: 16),
            // Barcode display placeholder
            Container(
              width: double.infinity,
              height: 80,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
              child: Center(
                child: Text(pr.barcode, style: GoogleFonts.inter(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 2)),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
            ),
          ]),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════
  // UPSELL SERVICES DIALOG
  // ═══════════════════════════════════════════════════
  void _showUpsellServicesDialog(BuildContext context) {
    final db = ref.read(supabaseServiceProvider);
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '0.00');
    final durCtrl = TextEditingController(text: '0');
    String category = 'Recovery';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Manage Upsell Services', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          content: SizedBox(
            width: 440, height: 400,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              _label('SERVICE NAME'), TextField(controller: nameCtrl, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
              const SizedBox(height: 8),
              _label('CATEGORY'),
              DropdownButtonFormField<String>(value: category, items: ['Recovery', 'Wellness', 'Nutrition', 'Assessment', 'Other'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), onChanged: (v) => setDialogState(() => category = v ?? category), decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
              const SizedBox(height: 8),
              _label('DESCRIPTION'), TextField(controller: descCtrl, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('PRICE (G\$)'), TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)))])),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('DURATION (MIN)'), TextField(controller: durCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)))])),
              ]),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) return;
                  final price = double.tryParse(priceCtrl.text) ?? 0;
                  await db.addUpsellService({'name': nameCtrl.text.trim(), 'category': category, 'description': descCtrl.text.trim(), 'price': price, 'duration_minutes': int.tryParse(durCtrl.text) ?? 0});
                  nameCtrl.clear(); descCtrl.clear(); priceCtrl.text = '0.00'; durCtrl.text = '0';
                  setDialogState(() {});
                },
                icon: const Icon(Icons.add_rounded, size: 14),
                label: const Text('Add Service'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.white),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: db.allUpsellServices(),
                  builder: (ctx, snap) {
                    final services = snap.data ?? [];
                    if (services.isEmpty) return const Center(child: Text('No services yet', style: TextStyle(fontSize: 12, color: Colors.grey)));
                    return ListView.builder(
                      itemCount: services.length,
                      itemBuilder: (_, i) {
                        final svc = services[i];
                        return ListTile(
                          dense: true,
                          title: Text(svc['name'] ?? '', style: const TextStyle(fontSize: 12)),
                          subtitle: Text('${svc['category']} • G\$${svc['price']}', style: const TextStyle(fontSize: 10)),
                          trailing: IconButton(icon: const Icon(Icons.delete_outline_rounded, size: 16, color: AppColors.red), onPressed: () async { await db.removeUpsellService(svc['id']); setDialogState(() {}); }),
                        );
                      },
                    );
                  },
                ),
              ),
            ]),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════
  static Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(text, style: GoogleFonts.inter(color: AppColors.darkText3, fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
  );

  static Widget _infoRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(children: [
      SizedBox(width: 80, child: Text(label, style: GoogleFonts.inter(color: AppColors.darkText3, fontSize: 10))),
      Expanded(child: Text(value, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600))),
    ]),
  );
}

class _ActionChip extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionChip({required this.label, required this.icon, required this.color, required this.onTap});
  @override
  State<_ActionChip> createState() => _ActionChipState();
}

class _ActionChipState extends State<_ActionChip> {
  bool _hovering = false;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _hovering ? widget.color.withValues(alpha: 0.15) : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _hovering ? widget.color.withValues(alpha: 0.4) : (isDark ? AppColors.darkBorder : AppColors.lightBorder)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(widget.icon, size: 13, color: _hovering ? widget.color : (isDark ? AppColors.darkText3 : AppColors.lightText3)),
            const SizedBox(width: 5),
            Text(widget.label, style: GoogleFonts.inter(color: _hovering ? widget.color : (isDark ? AppColors.darkText2 : AppColors.lightText2), fontSize: 11, fontWeight: FontWeight.w500)),
          ]),
        ),
      ),
    );
  }
}
