import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/cinematic_theme.dart';
import '../../core/config/constants.dart';
import '../../core/providers.dart';
import '../../core/models/session.dart';
import '../../core/models/member.dart';
import '../../core/services/session_service.dart';
import '../../core/widgets/cinematic_lighting.dart';
import '../../core/widgets/onboarding_overlay.dart';
import '../../core/config/onboarding_data.dart';
import '../../core/widgets/responsive_builder.dart';

class POSScreen extends ConsumerStatefulWidget {
  const POSScreen({super.key});

  @override
  ConsumerState<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends ConsumerState<POSScreen> {
  final SessionService _sessionService = SessionService();
  final TextEditingController _memberIdController = TextEditingController();
  final TextEditingController _barcodeController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  
  Member? _selectedMember;
  List<Product> _products = [];
  List<SaleItem> _cartItems = [];
  List<Branch> _branches = [];
  Branch? _selectedBranch;
  double _discount = 0.0;
  final TextEditingController _discountController = TextEditingController(text: '0');

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final products = await _sessionService.getActiveProducts();
      final branches = await _sessionService.getActiveBranches();
      setState(() {
        _products = products;
        _branches = branches;
        if (branches.isNotEmpty) {
          _selectedBranch = branches.first;
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  Future<void> _searchMember() async {
    final memberId = _memberIdController.text.trim();
    if (memberId.isEmpty) return;

    try {
      final members = await ref.read(membersProvider.future);
      final member = members.firstWhere(
        (m) => m.systemId == memberId || m.id == memberId,
        orElse: () => members.firstWhere(
          (m) => m.phone == memberId || m.email == memberId,
          orElse: () => throw Exception('Member not found'),
        ),
      );
      setState(() {
        _selectedMember = member;
      });
    } catch (e) {
      setState(() {
        _selectedMember = null;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Member not found: $e')),
        );
      }
    }
  }

  Future<void> _addProductByBarcode() async {
    final barcode = _barcodeController.text.trim();
    if (barcode.isEmpty) return;

    try {
      final product = await _sessionService.getProductByBarcode(barcode);
      if (product != null) {
        _addToCart(product);
        _barcodeController.clear();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Product not found')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _addToCart(Product product) {
    if (product.stock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product out of stock')),
      );
      return;
    }

    setState(() {
      final index = _cartItems.indexWhere((item) => item.productId == product.id);
      if (index == -1) {
        _cartItems.add(SaleItem(
          productId: product.id,
          productName: product.name,
          quantity: 1,
          unitPrice: product.price,
          totalPrice: product.price,
        ));
      } else {
        final existing = _cartItems[index];
        _cartItems[index] = SaleItem(
          productId: existing.productId,
          productName: existing.productName,
          quantity: existing.quantity + 1,
          unitPrice: existing.unitPrice,
          totalPrice: (existing.quantity + 1) * existing.unitPrice,
        );
      }
    });
  }

  void _removeFromCart(int index) {
    setState(() {
      _cartItems.removeAt(index);
    });
  }

  void _updateQuantity(int index, int quantity) {
    if (quantity <= 0) {
      _removeFromCart(index);
      return;
    }

    setState(() {
      final item = _cartItems[index];
      _cartItems[index] = SaleItem(
        productId: item.productId,
        productName: item.productName,
        quantity: quantity,
        unitPrice: item.unitPrice,
        totalPrice: quantity * item.unitPrice,
      );
    });
  }

  double get _totalAmount {
    return _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  double get _finalAmount {
    return _totalAmount - _discount;
  }

  Future<void> _completeSale() async {
    if (_selectedMember == null || _selectedBranch == null || _cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select member, branch, and add products')),
      );
      return;
    }

    try {
      final sale = Sale(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        memberId: _selectedMember!.id,
        branchId: _selectedBranch!.id,
        items: _cartItems,
        totalAmount: _totalAmount,
        discount: _discount,
        finalAmount: _finalAmount,
        paymentMethod: 'cash',
        saleDate: DateTime.now(),
        createdAt: DateTime.now(),
      );

      await _sessionService.createSale(sale);

      setState(() {
        _cartItems.clear();
        _discount = 0.0;
        _discountController.text = '0';
        _selectedMember = null;
        _memberIdController.clear();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sale completed successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error completing sale: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentUser = ref.watch(currentUserProvider);
    
    // RBAC: Check POS permissions
    bool canSell = currentUser?.role == 'admin' || currentUser?.role == 'super_admin' || currentUser?.role == 'developer' || currentUser?.role == 'receptionist';
    bool canViewSales = currentUser?.role == 'admin' || currentUser?.role == 'super_admin' || currentUser?.role == 'developer' || currentUser?.role == 'receptionist';
    bool canManageProducts = currentUser?.role == 'admin' || currentUser?.role == 'super_admin' || currentUser?.role == 'developer';
    
    if (!canSell && !canViewSales) {
      return Scaffold(
        backgroundColor: isDark ? CinematicColors.cinematicBg : CinematicColors.cinematicLightBg,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_rounded, size: 64, color: CinematicColors.neonCyan),
              const SizedBox(height: 16),
              Text(
                'Access Denied',
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You do not have permission to access POS',
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: isDark ? CinematicColors.cinematicDarkText2 : CinematicColors.cinematicLightText2,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return OnboardingOverlay(
      tutorial: OnboardingTutorial.pos,
      autoStart: true,
      child: CinematicLighting(
      primaryColor: CinematicColors.neonCyan,
      secondaryColor: CinematicColors.neonPurple,
      enableParticles: false,
      enableOrbLighting: false,
      child: Scaffold(
        backgroundColor: isDark ? CinematicColors.cinematicBg : CinematicColors.cinematicLightBg,
        appBar: AppBar(
          title: Text(
            'Point of Sale',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Padding(
            padding: EdgeInsets.all(ResponsiveBuilder.isMobile(context) ? 16 : 32),
            child: ResponsiveBuilder(
              mobile: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProductPanel(isDark),
                    const SizedBox(height: 24),
                    _buildCartPanel(isDark),
                  ],
                ),
              ),
              desktop: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: _buildProductPanel(isDark),
                  ),
                  const SizedBox(width: 32),
                  Expanded(
                    flex: 1,
                    child: _buildCartPanel(isDark),
                  ),
                ],
              ),
            ),
          ),
      ),
      ),
    );
  }

  Widget _buildProductPanel(bool isDark) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Member and branch selection
          GlassmorphismContainer(
            opacity: 0.1,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Customer & Branch',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _memberIdController,
                        decoration: InputDecoration(
                          labelText: 'Member ID / Phone / Email',
                          prefixIcon: const Icon(Icons.person_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _searchMember,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CinematicColors.neonCyan,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Search'),
                    ),
                  ],
                ),
                if (_selectedMember != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: CinematicColors.neonCyan.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: CinematicColors.neonCyan.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          child: Text(_selectedMember!.initials),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedMember!.fullName,
                                style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
                                ),
                              ),
                              Text(
                                _selectedMember!.subscriptionPlan,
                                style: GoogleFonts.outfit(
                                  fontSize: 12,
                                  color: isDark ? CinematicColors.cinematicDarkText2 : CinematicColors.cinematicLightText2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                DropdownButtonFormField<Branch>(
                  value: _selectedBranch,
                  decoration: InputDecoration(
                    labelText: 'Branch',
                    prefixIcon: const Icon(Icons.location_on_rounded),
                  ),
                  items: _branches.map((branch) {
                    return DropdownMenuItem(
                      value: branch,
                      child: Text(branch.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedBranch = value;
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Barcode input
          GlassmorphismContainer(
            opacity: 0.1,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Scan Barcode',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _barcodeController,
                        decoration: InputDecoration(
                          labelText: 'Barcode',
                          prefixIcon: const Icon(Icons.qr_code_scanner_rounded),
                        ),
                        onSubmitted: (_) => _addProductByBarcode(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _addProductByBarcode,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CinematicColors.neonPurple,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Add'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Product grid
          Text(
            'Products',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: ResponsiveBuilder.isMobile(context) ? 400 : 600,
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: ResponsiveBuilder.isMobile(context) ? 2 : 3,
                childAspectRatio: ResponsiveBuilder.isMobile(context) ? 0.75 : 0.8,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: _products.length,
              itemBuilder: (context, index) {
                final product = _products[index];
                return _buildProductCard(product, isDark);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product, bool isDark) {
    return GlassmorphismContainer(
      opacity: 0.1,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 80,
            decoration: BoxDecoration(
              color: CinematicColors.neonCyan.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: product.imageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(product.imageUrl!, fit: BoxFit.cover),
                  )
                : const Icon(Icons.inventory_2_rounded, size: 40, color: CinematicColors.neonCyan),
          ),
          const SizedBox(height: 12),
          Text(
            product.name,
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            'G\$${product.price.toStringAsFixed(2)}',
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: CinematicColors.neonCyan,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Stock: ${product.stock}',
            style: GoogleFonts.outfit(
              fontSize: 12,
              color: isDark ? CinematicColors.cinematicDarkText2 : CinematicColors.cinematicLightText2,
            ),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: () => _addToCart(product),
            style: ElevatedButton.styleFrom(
              backgroundColor: CinematicColors.neonCyan,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 36),
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Widget _buildCartPanel(bool isDark) {
    return GlassmorphismContainer(
      opacity: 0.1,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Shopping Cart',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _cartItems.isEmpty
                ? Center(
                    child: Text(
                      'Cart is empty',
                      style: GoogleFonts.outfit(
                        color: isDark ? CinematicColors.cinematicDarkText2 : CinematicColors.cinematicLightText2,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: _cartItems.length,
                    itemBuilder: (context, index) {
                      final item = _cartItems[index];
                      return _buildCartItem(item, index, isDark);
                    },
                  ),
          ),
          const SizedBox(height: 16),
          // Discount input
          TextField(
            controller: _discountController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Discount',
              prefixIcon: const Icon(Icons.local_offer_rounded),
              suffixText: 'G\$',
            ),
            onChanged: (value) {
              setState(() {
                _discount = double.tryParse(value) ?? 0.0;
              });
            },
          ),
          const SizedBox(height: 16),
          // Totals
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: CinematicColors.neonPurple.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: CinematicColors.neonPurple.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Subtotal',
                      style: GoogleFonts.outfit(
                        color: isDark ? CinematicColors.cinematicDarkText2 : CinematicColors.cinematicLightText2,
                      ),
                    ),
                    Text(
                      'G\$${_totalAmount.toStringAsFixed(2)}',
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Discount',
                      style: GoogleFonts.outfit(
                        color: isDark ? CinematicColors.cinematicDarkText2 : CinematicColors.cinematicLightText2,
                      ),
                    ),
                    Text(
                      '-G\$${_discount.toStringAsFixed(2)}',
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        color: CinematicColors.neonOrange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total',
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
                      ),
                    ),
                    Text(
                      'G\$${_finalAmount.toStringAsFixed(2)}',
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        color: CinematicColors.neonCyan,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _cartItems.isEmpty ? null : _completeSale,
            style: ElevatedButton.styleFrom(
              backgroundColor: CinematicColors.neonCyan,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 56),
            ),
            child: Text(
              'Complete Sale',
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(SaleItem item, int index, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? CinematicColors.cinematicSurface : CinematicColors.cinematicLightSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.productName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Flexible(
                child: Text(
                  'G\$${item.unitPrice.toStringAsFixed(2)}',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: isDark ? CinematicColors.cinematicDarkText2 : CinematicColors.cinematicLightText2,
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () => _updateQuantity(index, item.quantity - 1),
                    iconSize: 20,
                  ),
                  Text(
                    '${item.quantity}',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w600,
                      color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => _updateQuantity(index, item.quantity + 1),
                    iconSize: 20,
                  ),
                ],
              ),
              Text(
                'G\$${item.totalPrice.toStringAsFixed(2)}',
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w600,
                  color: CinematicColors.neonCyan,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _memberIdController.dispose();
    _barcodeController.dispose();
    _searchController.dispose();
    _discountController.dispose();
    super.dispose();
  }
}
