import '../models/models.dart';
import '../repositories/subscription_repository.dart';
export '../repositories/subscription_repository.dart' show SubscriptionRepository;

/// Use cases for Subscription business operations.
class GetActiveSubscriptionsUseCase {
  final SubscriptionRepository _repository;

  GetActiveSubscriptionsUseCase(this._repository);

  /// Returns all active subscription plans ordered by price.
  Future<List<SubscriptionPlan>> call() async {
    return _repository.getAll();
  }
}

class CreateSubscriptionUseCase {
  final SubscriptionRepository _repository;

  CreateSubscriptionUseCase(this._repository);

  /// Creates a new subscription plan with validation.
  Future<SubscriptionPlan> call({
    required String name,
    required String type,
    required double price,
    int durationMonths = 1,
    String features = '[]',
  }) async {
    // Validate
    if (name.trim().isEmpty) {
      throw const SubscriptionValidationException('Plan name is required');
    }
    if (price < 0) {
      throw const SubscriptionValidationException('Price cannot be negative');
    }
    if (durationMonths < 1) {
      throw const SubscriptionValidationException(
          'Duration must be at least 1 month');
    }

    final plan = SubscriptionPlan(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      type: type,
      price: price,
      durationMonths: durationMonths,
      features: features,
      isActive: true,
    );

    return _repository.create(plan);
  }
}

class UpdateSubscriptionUseCase {
  final SubscriptionRepository _repository;

  UpdateSubscriptionUseCase(this._repository);

  /// Updates an existing subscription plan with validation.
  Future<SubscriptionPlan> call({
    required String planId,
    required Map<String, dynamic> data,
  }) async {
    if (planId.isEmpty) {
      throw const SubscriptionValidationException('Plan ID is required');
    }

    // Validate price if provided
    if (data.containsKey('price')) {
      final price = data['price'];
      if (price is num && price < 0) {
        throw const SubscriptionValidationException('Price cannot be negative');
      }
    }

    return _repository.update(planId, data);
  }
}

class ToggleSubscriptionUseCase {
  final SubscriptionRepository _repository;

  ToggleSubscriptionUseCase(this._repository);

  /// Activates or deactivates a subscription plan.
  Future<SubscriptionPlan> call({
    required String planId,
    required bool isActive,
  }) async {
    if (planId.isEmpty) {
      throw const SubscriptionValidationException('Plan ID is required');
    }

    return _repository.setActive(planId, isActive);
  }
}

class GetSubscriptionStatsUseCase {
  final SubscriptionRepository _repository;

  GetSubscriptionStatsUseCase(this._repository);

  /// Returns aggregate statistics for subscription plans.
  Future<SubscriptionStats> call() async {
    final allPlans = await _repository.getAllIncludingInactive();
    final activePlans = allPlans.where((p) => p.isActive).toList();
    final inactivePlans = allPlans.where((p) => !p.isActive).toList();

    final typeCounts = <String, int>{};
    for (final p in allPlans) {
      typeCounts[p.type] = (typeCounts[p.type] ?? 0) + 1;
    }

    final totalRevenue = activePlans.fold<double>(0, (sum, p) => sum + p.price);

    return SubscriptionStats(
      total: allPlans.length,
      active: activePlans.length,
      inactive: inactivePlans.length,
      typeCounts: typeCounts,
      averagePrice: activePlans.isEmpty ? 0 : totalRevenue / activePlans.length,
      totalMonthlyRevenue: totalRevenue,
    );
  }
}

/// Stats DTO for subscription aggregate data.
class SubscriptionStats {
  final int total;
  final int active;
  final int inactive;
  final Map<String, int> typeCounts;
  final double averagePrice;
  final double totalMonthlyRevenue;

  const SubscriptionStats({
    required this.total,
    required this.active,
    required this.inactive,
    required this.typeCounts,
    required this.averagePrice,
    required this.totalMonthlyRevenue,
  });
}

/// Thrown when subscription validation fails.
class SubscriptionValidationException implements Exception {
  final String message;
  const SubscriptionValidationException(this.message);

  @override
  String toString() => 'SubscriptionValidationException: $message';
}
