import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/session.dart';
import '../models/member.dart';

class SessionService {
  final SupabaseClient _client = Supabase.instance.client;
  final _uuid = const Uuid();

  // Get all training sessions
  Future<List<TrainingSession>> getAllSessions() async {
    try {
      final response = await _client.from('training_sessions').select('*').order('check_in_time', ascending: false);
      return response.map((json) => TrainingSession.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to fetch sessions: $e');
    }
  }

  // Get sessions by member
  Future<List<TrainingSession>> getSessionsByMember(String memberId) async {
    try {
      final response = await _client.from('training_sessions').select('*').eq('member_id', memberId).order('check_in_time', ascending: false);
      return response.map((json) => TrainingSession.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to fetch member sessions: $e');
    }
  }

  // Get sessions by branch
  Future<List<TrainingSession>> getSessionsByBranch(String branchId) async {
    try {
      final response = await _client.from('training_sessions').select('*').eq('branch_id', branchId).order('check_in_time', ascending: false);
      return response.map((json) => TrainingSession.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to fetch branch sessions: $e');
    }
  }

  // Get active sessions
  Future<List<TrainingSession>> getActiveSessions() async {
    try {
      final response = await _client.from('training_sessions').select('*').eq('status', 'active').order('check_in_time', ascending: false);
      return response.map((json) => TrainingSession.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to fetch active sessions: $e');
    }
  }

  // Check in member
  Future<TrainingSession> checkInMember(String memberId, String branchId, {String? coachId, String? notes}) async {
    try {
      final session = TrainingSession(
        id: _uuid.v4(),
        memberId: memberId,
        branchId: branchId,
        coachId: coachId,
        checkInTime: DateTime.now(),
        status: 'active',
        notes: notes,
        createdAt: DateTime.now(),
      );
      final response = await _client.from('training_sessions').insert(session.toJson()).select().single();
      return TrainingSession.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to check in member: $e');
    }
  }

  // Check out member
  Future<TrainingSession> checkOutMember(String sessionId) async {
    try {
      final response = await _client.from('training_sessions').update({
        'check_out_time': DateTime.now().toIso8601String(),
        'status': 'completed',
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', sessionId).select().single();
      return TrainingSession.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to check out member: $e');
    }
  }

  // Cancel session
  Future<TrainingSession> cancelSession(String sessionId) async {
    try {
      final response = await _client.from('training_sessions').update({
        'status': 'cancelled',
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', sessionId).select().single();
      return TrainingSession.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to cancel session: $e');
    }
  }

  // Get all branches
  Future<List<Branch>> getAllBranches() async {
    try {
      final response = await _client.from('branches').select('*').order('name');
      return response.map((json) => Branch.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to fetch branches: $e');
    }
  }

  // Get active branches
  Future<List<Branch>> getActiveBranches() async {
    try {
      final response = await _client.from('branches').select('*').eq('is_active', true).order('name');
      return response.map((json) => Branch.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to fetch active branches: $e');
    }
  }

  // Get branch by ID
  Future<Branch?> getBranchById(String id) async {
    try {
      final response = await _client.from('branches').select('*').eq('id', id).maybeSingle();
      if (response == null) return null;
      return Branch.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to fetch branch: $e');
    }
  }

  // Create branch
  Future<Branch> createBranch(Branch branch) async {
    try {
      final response = await _client.from('branches').insert(branch.toJson()).select().single();
      return Branch.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to create branch: $e');
    }
  }

  // Update branch
  Future<Branch> updateBranch(Branch branch) async {
    try {
      final response = await _client.from('branches').update(branch.toJson()).eq('id', branch.id).select().single();
      return Branch.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to update branch: $e');
    }
  }

  // Delete branch
  Future<void> deleteBranch(String id) async {
    try {
      await _client.from('branches').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete branch: $e');
    }
  }

  // Activate branch
  Future<Branch> activateBranch(String id) async {
    try {
      final branch = await getBranchById(id);
      if (branch == null) throw Exception('Branch not found');
      final updatedBranch = Branch(
        id: branch.id,
        name: branch.name,
        location: branch.location,
        address: branch.address,
        phone: branch.phone,
        email: branch.email,
        isActive: true,
        createdAt: branch.createdAt,
        updatedAt: DateTime.now(),
      );
      return await updateBranch(updatedBranch);
    } catch (e) {
      throw Exception('Failed to activate branch: $e');
    }
  }

  // Deactivate branch
  Future<Branch> deactivateBranch(String id) async {
    try {
      final branch = await getBranchById(id);
      if (branch == null) throw Exception('Branch not found');
      final updatedBranch = Branch(
        id: branch.id,
        name: branch.name,
        location: branch.location,
        address: branch.address,
        phone: branch.phone,
        email: branch.email,
        isActive: false,
        createdAt: branch.createdAt,
        updatedAt: DateTime.now(),
      );
      return await updateBranch(updatedBranch);
    } catch (e) {
      throw Exception('Failed to deactivate branch: $e');
    }
  }

  // Get all products
  Future<List<Product>> getAllProducts() async {
    try {
      final response = await _client.from('products').select('*').order('name');
      return response.map((json) => Product.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to fetch products: $e');
    }
  }

  // Get active products
  Future<List<Product>> getActiveProducts() async {
    try {
      final response = await _client.from('products').select('*').eq('is_active', true).order('name');
      return response.map((json) => Product.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to fetch active products: $e');
    }
  }

  // Get product by barcode
  Future<Product?> getProductByBarcode(String barcode) async {
    try {
      final response = await _client.from('products').select('*').eq('barcode', barcode).maybeSingle();
      if (response == null) return null;
      return Product.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to fetch product by barcode: $e');
    }
  }

  // Get product by ID
  Future<Product?> getProductById(String id) async {
    try {
      final response = await _client.from('products').select('*').eq('id', id).maybeSingle();
      if (response == null) return null;
      return Product.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to fetch product: $e');
    }
  }

  // Create product
  Future<Product> createProduct(Product product) async {
    try {
      final response = await _client.from('products').insert(product.toJson()).select().single();
      return Product.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to create product: $e');
    }
  }

  // Update product
  Future<Product> updateProduct(Product product) async {
    try {
      final response = await _client.from('products').update(product.toJson()).eq('id', product.id).select().single();
      return Product.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to update product: $e');
    }
  }

  // Delete product
  Future<void> deleteProduct(String id) async {
    try {
      await _client.from('products').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete product: $e');
    }
  }

  // Update product stock
  Future<Product> updateProductStock(String productId, int quantity) async {
    try {
      final product = await getProductById(productId);
      if (product == null) throw Exception('Product not found');
      final updatedProduct = Product(
        id: product.id,
        name: product.name,
        description: product.description,
        price: product.price,
        category: product.category,
        stock: product.stock + quantity,
        barcode: product.barcode,
        imageUrl: product.imageUrl,
        isActive: product.isActive,
        createdAt: product.createdAt,
        updatedAt: DateTime.now(),
      );
      return await updateProduct(updatedProduct);
    } catch (e) {
      throw Exception('Failed to update product stock: $e');
    }
  }

  // Create sale
  Future<Sale> createSale(Sale sale) async {
    try {
      // Update product stock
      for (final item in sale.items) {
        await updateProductStock(item.productId, -item.quantity);
      }
      
      final response = await _client.from('sales').insert(sale.toJson()).select().single();
      return Sale.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to create sale: $e');
    }
  }

  // Get all sales
  Future<List<Sale>> getAllSales() async {
    try {
      final response = await _client.from('sales').select('*').order('sale_date', ascending: false);
      return response.map((json) => Sale.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to fetch sales: $e');
    }
  }

  // Get sales by member
  Future<List<Sale>> getSalesByMember(String memberId) async {
    try {
      final response = await _client.from('sales').select('*').eq('member_id', memberId).order('sale_date', ascending: false);
      return response.map((json) => Sale.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to fetch member sales: $e');
    }
  }

  // Get sales by branch
  Future<List<Sale>> getSalesByBranch(String branchId) async {
    try {
      final response = await _client.from('sales').select('*').eq('branch_id', branchId).order('sale_date', ascending: false);
      return response.map((json) => Sale.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to fetch branch sales: $e');
    }
  }

  // Get sales by date range
  Future<List<Sale>> getSalesByDateRange(DateTime startDate, DateTime endDate) async {
    try {
      final response = await _client.from('sales').select('*').gte('sale_date', startDate.toIso8601String()).lte('sale_date', endDate.toIso8601String()).order('sale_date', ascending: false);
      return response.map((json) => Sale.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to fetch sales by date range: $e');
    }
  }
}
