# Membership + Services Architecture

## Overview

This document describes the new flexible membership and services architecture that replaces the fixed customer type system (PT Client, Self Training, Hybrid Client) with a more adaptable Membership + Services model.

## Key Concepts

### Centralized Customer Profile
- **Single customer ID** across all 8 branches
- Customer can access any branch with their membership
- All transactions (visits, purchases, PT sessions) linked to centralized profile
- No branch-specific customer accounts

### Membership + Services Model

Instead of fixed customer types, each customer has:

1. **Membership** (base access level)
   - Basic: Gym access only
   - Premium: Gym + group classes
   - VIP: Gym + classes + PT sessions + priority booking

2. **Services** (add-ons)
   - PT Sessions (single, pack of 4, pack of 8, unlimited)
   - Nutrition Plans
   - Body Assessments
   - Massage Therapy
   - Other services

This allows customers to move between scenarios without changing account type:
- Self Training: Membership only
- PT Client: Membership + PT Sessions
- Hybrid: Membership + occasional PT bookings

## Database Schema

### Tables

#### 1. `membership_types`
Defines available membership tiers:
- `id`, `name`, `name_ar`
- `description`, `description_ar`
- `price_monthly`, `price_yearly`
- `features` (JSON array)
- `max_branches` (how many branches they can access)
- `allows_guest_pass`
- `is_active`, `sort_order`

#### 2. `customer_memberships`
Active membership for each customer:
- `id`, `customer_id` (references admin_users.customer_id)
- `membership_type_id` (references membership_types)
- `branch_id` (home branch, not restricted)
- `start_date`, `end_date`
- `auto_renew`, `status`
- `payment_method`, `payment_frequency`
- `notes`

#### 3. `service_types`
Available service categories:
- `id`, `name`, `name_ar`
- `category` ('pt', 'nutrition', 'massage', 'assessment', 'other')
- `description`, `description_ar`
- `base_price`, `duration_minutes`
- `is_recurring`, `is_active`, `sort_order`

#### 4. `customer_services`
Purchased services for a customer:
- `id`, `customer_id`
- `service_type_id`
- `trainer_id` (for PT services)
- `branch_id`
- `purchase_date`, `start_date`, `end_date`
- `quantity_remaining` (NULL for unlimited)
- `status`, `price_paid`, `notes`

#### 5. `transactions`
Centralized transaction tracking:
- `id`, `customer_id`, `branch_id`
- `transaction_type` ('visit', 'purchase', 'pt_session', 'service_usage', etc.)
- `amount`, `currency`, `payment_method`
- `reference_id`, `reference_table` (links to related records)
- `description`, `metadata` (JSONB)
- `created_at`, `created_by`

#### 6. `trainer_availability`
Multi-branch trainer availability:
- `id`, `trainer_id`, `branch_id`
- `day_of_week` (1=Monday, 7=Sunday)
- `start_time`, `end_time`
- `is_available`, `notes`

#### 7. `branch_visits`
Check-in/check-out tracking:
- `id`, `customer_id`, `branch_id`
- `check_in`, `check_out`
- `visit_method` ('qr', 'manual', 'mobile_app', 'biometric')
- `purpose`, `notes`

### Database Functions

#### `get_customer_active_services(customer_id)`
Returns active services for a customer with trainer and branch details.

#### `log_transaction(...)`
Logs a transaction with all required parameters.

#### `can_access_branch(customer_id, branch_id)`
Checks if customer can access a specific branch based on membership.

#### `decrement_service_quantity(service_id, quantity)`
Decrements service quantity (for PT session packs).

## Dart Models

### `lib/core/models/membership.dart`

```dart
class MembershipType {
  final String id;
  final String name;
  final String? nameAr;
  final String description;
  final String? descriptionAr;
  final double priceMonthly;
  final double priceYearly;
  final List<String> features;
  final int maxBranches;
  final bool allowsGuestPass;
  final bool isActive;
  final int sortOrder;
  final DateTime createdAt;
}

class CustomerMembership {
  final String id;
  final String customerId;
  final String membershipTypeId;
  final String? membershipTypeName;
  final String? branchId;
  final String? branchName;
  final DateTime startDate;
  final DateTime endDate;
  final bool autoRenew;
  final String status;
  final String? paymentMethod;
  final String paymentFrequency;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  bool get isActive;
  int get daysRemaining;
}
```

### `lib/core/models/service.dart`

```dart
class ServiceType {
  final String id;
  final String name;
  final String? nameAr;
  final String category;
  final String description;
  final String? descriptionAr;
  final double basePrice;
  final int durationMinutes;
  final bool isRecurring;
  final bool isActive;
  final int sortOrder;
  final DateTime createdAt;
}

class CustomerService {
  final String id;
  final String customerId;
  final String serviceTypeId;
  final String? serviceTypeName;
  final String? serviceCategory;
  final String? trainerId;
  final String? trainerName;
  final String? branchId;
  final String? branchName;
  final DateTime purchaseDate;
  final DateTime startDate;
  final DateTime? endDate;
  final int? quantityRemaining;
  final String status;
  final double pricePaid;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  bool get isActive;
  bool get isPTService;
  bool get isNutritionService;
  bool get isUnlimited;
}

class Transaction {
  final String id;
  final String customerId;
  final String? branchId;
  final String? branchName;
  final String transactionType;
  final double amount;
  final String currency;
  final String? paymentMethod;
  final String? referenceId;
  final String? referenceTable;
  final String? description;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final String? createdBy;
}

class TrainerAvailability {
  final String id;
  final String trainerId;
  final String? trainerName;
  final String branchId;
  final String? branchName;
  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final bool isAvailable;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  String get dayName;
}

class BranchVisit {
  final String id;
  final String customerId;
  final String branchId;
  final String? branchName;
  final DateTime checkIn;
  final DateTime? checkOut;
  final String visitMethod;
  final String? purpose;
  final String? notes;
  final DateTime createdAt;
  
  Duration? get duration;
}
```

## Mobile App Integration

### Provider Updates

Added to `mobile_providers.dart`:

```dart
/// Customer membership (new architecture)
final customerMembershipProvider =
    FutureProvider.family<Map<String, dynamic>?, String>((
      ref,
      customerId,
    ) async {
      final svc = ref.watch(mobileServiceProvider);
      return svc.getCustomerMembership(customerId);
    });

/// Customer active services (new architecture)
final customerServicesProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((
      ref,
      customerId,
    ) async {
      final svc = ref.watch(mobileServiceProvider);
      return svc.getCustomerServices(customerId);
    });

/// Branch visits for a customer
final branchVisitsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((
      ref,
      customerId,
    ) async {
      final svc = ref.watch(mobileServiceProvider);
      return svc.getBranchVisits(customerId);
    });
```

### Service Methods

Added to `MobileSupabaseService`:

```dart
Future<Map<String, dynamic>?> getCustomerMembership(String customerId)
Future<List<Map<String, dynamic>>> getCustomerServices(String customerId)
Future<List<Map<String, dynamic>>> getBranchVisits(String customerId)
Future<List<Map<String, dynamic>>> getTrainerAvailability(String trainerId)
Future<List<Map<String, dynamic>>> getAvailableTrainers(String branchId, int dayOfWeek)
Future<String> logTransaction({...})
Future<bool> canAccessBranch(String customerId, String branchId)
Future<bool> decrementServiceQuantity(String serviceId, {int quantity = 1})
```

### MobileUser Model Update

Added `customerId` field to support centralized customer profile:

```dart
class MobileUser {
  // ... existing fields
  final String? customerId; // New: centralized customer ID
  // ...
}
```

### Dashboard Screen Updates

The mobile home screen now dynamically shows/hides features based on active services:

```dart
final customerId = user?.customerId ?? user?.id;
final servicesAsync = customerId != null 
    ? ref.watch(customerServicesProvider(customerId))
    : const AsyncValue.data([]);

servicesAsync.when(
  data: (services) {
    final hasPTService = services.any((s) => 
      s['service_types']?['category'] == 'pt' && 
      s['status'] == 'active'
    );
    
    // Show "Request Trainer" if no PT service
    // Show "Classes" if has PT service
  },
)
```

## Customer Scenarios

### 1. Self Training Customer
- **Membership**: Basic or Premium
- **Services**: None
- **Home Screen Shows**: Nutrition, Progress, Shop, Request Trainer
- **Can Access**: All branches (if membership allows)
- **Trainer View**: Not visible to trainers

### 2. PT Client
- **Membership**: Any tier
- **Services**: PT Sessions (pack or unlimited)
- **Home Screen Shows**: Nutrition, Progress, Shop, Classes
- **Can Access**: All branches
- **Trainer View**: Visible to assigned trainer

### 3. Hybrid Client (On-demand PT)
- **Membership**: Any tier
- **Services**: None (or occasional PT bookings)
- **Home Screen Shows**: Nutrition, Progress, Shop, Request Trainer
- **Can Access**: All branches
- **Trainer View**: Visible when PT session booked

## Transaction Types

All activities are logged as transactions:

- `visit` - Gym check-in
- `purchase` - Product purchase
- `pt_session` - Personal training session
- `service_usage` - Any service usage
- `membership_renewal` - Membership renewal
- `membership_upgrade` - Membership tier change
- `freeze` - Membership freeze
- `refund` - Refund issued
- `guest_pass` - Guest pass usage
- `other` - Other transactions

## Trainer Availability System

Trainers can work across multiple branches with flexible schedules:

```dart
// Example: Trainer works at different branches on different days
TrainerAvailability(
  trainerId: 'trainer_123',
  branchId: 'branch_1',
  dayOfWeek: 1, // Monday
  startTime: '09:00',
  endTime: '13:00',
)

TrainerAvailability(
  trainerId: 'trainer_123',
  branchId: 'branch_3',
  dayOfWeek: 3, // Wednesday
  startTime: '14:00',
  endTime: '20:00',
)
```

## Migration Steps

1. **Apply Database Migration**
   ```bash
   supabase db push
   ```

2. **Update Mobile App**
   - Run `flutter pub get`
   - Test new providers
   - Verify dynamic UI changes

3. **Data Migration** (if needed)
   - Migrate existing members to new membership structure
   - Convert existing PT relationships to services
   - Generate customer IDs for existing users

## Benefits

1. **Flexibility**: Customers can add/remove services without changing account type
2. **Centralization**: Single customer profile across all branches
3. **Scalability**: Easy to add new service types
4. **Tracking**: Complete transaction history
5. **Multi-branch**: Trainers can work across branches
6. **Dynamic UI**: App adapts to customer's active services

## Future Enhancements

1. **Service Packages**: Bundle multiple services together
2. **Seasonal Offers**: Time-limited service promotions
3. **Family Plans**: Shared memberships with family members
4. **Corporate Accounts**: Company-wide memberships
5. **Service Expiration**: Automatic service expiration notifications
6. **Service Transfer**: Allow transferring services between customers
