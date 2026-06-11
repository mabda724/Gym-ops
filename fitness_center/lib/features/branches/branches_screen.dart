import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/cinematic_theme.dart';
import '../../core/models/session.dart';
import '../../core/services/session_service.dart';
import '../../core/widgets/cinematic_lighting.dart';
import '../../core/widgets/responsive_builder.dart';
import '../../core/widgets/onboarding_overlay.dart';
import '../../core/config/onboarding_data.dart';
import '../../core/config/theme.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/state_widget.dart';

class BranchesScreen extends ConsumerStatefulWidget {
  const BranchesScreen({super.key});

  @override
  ConsumerState<BranchesScreen> createState() => _BranchesScreenState();
}

class _BranchesScreenState extends ConsumerState<BranchesScreen> {
  final SessionService _sessionService = SessionService();
  List<Branch> _branches = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadBranches();
  }

  Future<void> _loadBranches() async {
    setState(() => _loading = true);
    try {
      final branches = await _sessionService.getAllBranches();
      setState(() {
        _branches = branches;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading branches: $e')),
        );
      }
    }
  }

  Future<void> _showAddBranchDialog() async {
    final nameController = TextEditingController();
    final locationController = TextEditingController();
    final addressController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Branch'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Branch Name'),
              ),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(labelText: 'Location'),
              ),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(labelText: 'Address'),
              ),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isEmpty || locationController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please fill in required fields')),
                );
                return;
              }

              try {
                final branch = Branch(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  location: locationController.text,
                  address: addressController.text,
                  phone: phoneController.text,
                  email: emailController.text,
                  isActive: true,
                  createdAt: DateTime.now(),
                );
                await _sessionService.createBranch(branch);
                Navigator.pop(context);
                _loadBranches();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Branch added successfully')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error adding branch: $e')),
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditBranchDialog(Branch branch) async {
    final nameController = TextEditingController(text: branch.name);
    final locationController = TextEditingController(text: branch.location);
    final addressController = TextEditingController(text: branch.address ?? '');
    final phoneController = TextEditingController(text: branch.phone ?? '');
    final emailController = TextEditingController(text: branch.email ?? '');

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Branch'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Branch Name'),
              ),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(labelText: 'Location'),
              ),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(labelText: 'Address'),
              ),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isEmpty || locationController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please fill in required fields')),
                );
                return;
              }

              try {
                final updatedBranch = Branch(
                  id: branch.id,
                  name: nameController.text,
                  location: locationController.text,
                  address: addressController.text,
                  phone: phoneController.text,
                  email: emailController.text,
                  isActive: branch.isActive,
                  createdAt: branch.createdAt,
                  updatedAt: DateTime.now(),
                );
                await _sessionService.updateBranch(updatedBranch);
                Navigator.pop(context);
                _loadBranches();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Branch updated successfully')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error updating branch: $e')),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleBranchStatus(Branch branch) async {
    try {
      if (branch.isActive) {
        await _sessionService.deactivateBranch(branch.id);
      } else {
        await _sessionService.activateBranch(branch.id);
      }
      _loadBranches();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Branch ${branch.isActive ? 'deactivated' : 'activated'}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating branch status: $e')),
        );
      }
    }
  }

  Future<void> _deleteBranch(Branch branch) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Branch'),
        content: Text('Are you sure you want to delete ${branch.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: CinematicColors.neonPink,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _sessionService.deleteBranch(branch.id);
        _loadBranches();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Branch deleted successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting branch: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return OnboardingOverlay(
      tutorial: OnboardingTutorial.branches,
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
            'Branch Management',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            ElevatedButton.icon(
              onPressed: _showAddBranchDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add Branch'),
              style: ElevatedButton.styleFrom(
                backgroundColor: CinematicColors.neonCyan,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(width: 16),
          ],
        ),
        body: _loading
            ? const Center(child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(),
              ))
            : _branches.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_city_rounded,
                          size: 64,
                          color: isDark ? CinematicColors.cinematicDarkText3 : CinematicColors.cinematicLightText3,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No branches found',
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            color: isDark ? CinematicColors.cinematicDarkText2 : CinematicColors.cinematicLightText2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add your first branch to get started',
                          style: GoogleFonts.outfit(
                            color: isDark ? CinematicColors.cinematicDarkText3 : CinematicColors.cinematicLightText3,
                          ),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: EdgeInsets.all(ResponsiveBuilder.isMobile(context) ? 16 : 32),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: ResponsiveBuilder.isMobile(context) ? 1 : ResponsiveBuilder.isTablet(context) ? 2 : 3,
                        childAspectRatio: 1.2,
                        crossAxisSpacing: 24,
                        mainAxisSpacing: 24,
                      ),
                      itemCount: _branches.length,
                      itemBuilder: (context, index) {
                        final branch = _branches[index];
                        return _buildBranchCard(branch, isDark);
                      },
                    ),
                  ),
      ),
    );
  }

  Widget _buildBranchCard(Branch branch, bool isDark) {
    return GlassmorphismContainer(
      opacity: 0.1,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: branch.isActive
                      ? CinematicColors.neonCyan.withValues(alpha: 0.1)
                      : CinematicColors.neonPink.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.location_on_rounded,
                  color: branch.isActive ? CinematicColors.neonCyan : CinematicColors.neonPink,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: branch.isActive
                      ? CinematicColors.neonGreen.withValues(alpha: 0.1)
                      : CinematicColors.neonPink.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: branch.isActive
                        ? CinematicColors.neonGreen.withValues(alpha: 0.3)
                        : CinematicColors.neonPink.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  branch.isActive ? 'Active' : 'Inactive',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: branch.isActive ? CinematicColors.neonGreen : CinematicColors.neonPink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            branch.name,
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isDark ? CinematicColors.cinematicDarkText : CinematicColors.cinematicLightText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            branch.location,
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: isDark ? CinematicColors.cinematicDarkText2 : CinematicColors.cinematicLightText2,
            ),
          ),
          if (branch.address != null) ...[
            const SizedBox(height: 4),
            Text(
              branch.address!,
              style: GoogleFonts.outfit(
                fontSize: 12,
                color: isDark ? CinematicColors.cinematicDarkText3 : CinematicColors.cinematicLightText3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const Spacer(),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.edit_rounded),
                onPressed: () => _showEditBranchDialog(branch),
                tooltip: 'Edit',
              ),
              IconButton(
                icon: Icon(
                  branch.isActive ? Icons.block_rounded : Icons.check_circle_rounded,
                ),
                onPressed: () => _toggleBranchStatus(branch),
                tooltip: branch.isActive ? 'Deactivate' : 'Activate',
              ),
              IconButton(
                icon: const Icon(Icons.delete_rounded),
                onPressed: () => _deleteBranch(branch),
                tooltip: 'Delete',
                color: CinematicColors.neonPink,
              ),
            ],
          ),
        ),
      ),
      ),
      ),
    );
  }
}
