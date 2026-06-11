import '../models/member.dart';
import '../repositories/member_repository.dart';

/// Use cases for Member business operations.
///
/// Each use case encapsulates a single business operation, including
/// validation, orchestration, and error handling. Screens should call
/// use cases instead of repositories directly.
class CreateMemberUseCase {
  final MemberRepository _repository;

  CreateMemberUseCase(this._repository);

  /// Creates a new member with validation and auto-generated system ID.
  ///
  /// Throws [MemberValidationException] if validation fails.
  Future<Member> call({
    required String firstName,
    required String lastName,
    String email = '',
    String phone = '',
    String branch = '',
    String coachId = '',
    String subscriptionPlan = 'Standard',
    String notes = '',
    String trainingCategory = '',
    String photoUrl = '',
  }) async {
    // Validate required fields
    if (firstName.trim().isEmpty) {
      throw const MemberValidationException('First name is required');
    }
    if (lastName.trim().isEmpty) {
      throw const MemberValidationException('Last name is required');
    }
    if (branch.isEmpty) {
      throw const MemberValidationException('Branch is required');
    }

    // Generate unique system ID
    final systemId = await _repository.generateNextSystemId();

    // Create member model
    final member = Member(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      systemId: systemId,
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      branch: branch,
      coachId: coachId,
      subscriptionPlan: subscriptionPlan,
      status: 'active',
      joinDate: DateTime.now().toIso8601String().substring(0, 10),
      lastVisit: DateTime.now().toIso8601String(),
      notes: notes.trim(),
      createdAt: DateTime.now().toIso8601String(),
      trainingCategory: trainingCategory,
      photoUrl: photoUrl,
    );

    return _repository.create(member);
  }
}

class UpdateMemberUseCase {
  final MemberRepository _repository;

  UpdateMemberUseCase(this._repository);

  /// Updates an existing member with validation.
  Future<Member> call({
    required String memberId,
    required Map<String, dynamic> data,
  }) async {
    if (memberId.isEmpty) {
      throw const MemberValidationException('Member ID is required');
    }

    // Trim string values
    final cleanedData = <String, dynamic>{};
    for (final entry in data.entries) {
      if (entry.value is String) {
        cleanedData[entry.key] = (entry.value as String).trim();
      } else {
        cleanedData[entry.key] = entry.value;
      }
    }

    return _repository.update(memberId, cleanedData);
  }
}

class BlockMemberUseCase {
  final MemberRepository _repository;

  BlockMemberUseCase(this._repository);

  /// Blocks a member with a reason. Validates that member exists and is active.
  Future<Member> call({
    required String memberId,
    required String reason,
  }) async {
    if (memberId.isEmpty) {
      throw const MemberValidationException('Member ID is required');
    }
    if (reason.trim().isEmpty) {
      throw const MemberValidationException('Reason for blocking is required');
    }

    final member = await _repository.getById(memberId);
    if (member == null) {
      throw const MemberValidationException('Member not found');
    }
    if (member.status == 'blocked') {
      throw const MemberValidationException('Member is already blocked');
    }

    return _repository.block(memberId, reason.trim());
  }
}

class UnblockMemberUseCase {
  final MemberRepository _repository;

  UnblockMemberUseCase(this._repository);

  /// Unblocks a member, restoring active status.
  Future<Member> call({required String memberId}) async {
    if (memberId.isEmpty) {
      throw const MemberValidationException('Member ID is required');
    }

    final member = await _repository.getById(memberId);
    if (member == null) {
      throw const MemberValidationException('Member not found');
    }
    if (!member.isBlocked) {
      throw const MemberValidationException('Member is not blocked');
    }

    return _repository.unblock(memberId);
  }
}

class GetFilteredMembersUseCase {
  final MemberRepository _repository;

  GetFilteredMembersUseCase(this._repository);

  /// Returns members filtered by branch, status, or both.
  Future<List<Member>> call({
    String? branchId,
    String? status,
    String? searchQuery,
  }) async {
    List<Member> members;

    if (branchId != null && branchId != 'All Branches') {
      members = await _repository.getByBranch(branchId);
    } else {
      members = await _repository.getAll();
    }

    if (status != null && status != 'All') {
      members = members.where((m) => m.status == status).toList();
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      members = members.where((m) {
        return m.fullName.toLowerCase().contains(query) ||
            m.email.toLowerCase().contains(query) ||
            m.systemId.toLowerCase().contains(query);
      }).toList();
    }

    return members;
  }
}

class GetMemberStatsUseCase {
  final MemberRepository _repository;

  GetMemberStatsUseCase(this._repository);

  /// Returns aggregate statistics for members.
  Future<MemberStats> call({String? branchId}) async {
    final allMembers = branchId != null
        ? await _repository.getByBranch(branchId)
        : await _repository.getAll();

    final active = allMembers.where((m) => m.status == 'active').length;
    final inactive = allMembers
        .where((m) =>
            m.status == 'inactive' ||
            m.status == 'expired' ||
            m.status == 'frozen')
        .length;
    final blocked = allMembers.where((m) => m.status == 'blocked').length;

    final planCounts = <String, int>{};
    for (final m in allMembers) {
      if (m.subscriptionPlan.isNotEmpty) {
        planCounts[m.subscriptionPlan] =
            (planCounts[m.subscriptionPlan] ?? 0) + 1;
      }
    }

    return MemberStats(
      total: allMembers.length,
      active: active,
      inactive: inactive,
      blocked: blocked,
      activeRate: allMembers.isEmpty ? 0 : active / allMembers.length,
      planCounts: planCounts,
    );
  }
}

/// Stats DTO for member aggregate data.
class MemberStats {
  final int total;
  final int active;
  final int inactive;
  final int blocked;
  final double activeRate;
  final Map<String, int> planCounts;

  const MemberStats({
    required this.total,
    required this.active,
    required this.inactive,
    required this.blocked,
    required this.activeRate,
    required this.planCounts,
  });
}

/// Thrown when member validation fails.
class MemberValidationException implements Exception {
  final String message;
  const MemberValidationException(this.message);

  @override
  String toString() => 'MemberValidationException: $message';
}
