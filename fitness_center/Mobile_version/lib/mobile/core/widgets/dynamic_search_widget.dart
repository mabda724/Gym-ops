// ═══════════════════════════════════════════════════════════════
// Dynamic Intent Search Architecture
// Implements Pillar 2: Recent Searches, Trending, Personalized Recommendations
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../providers/mobile_providers.dart';
import 'mobile_ui_utils.dart';

class DynamicSearchWidget extends ConsumerStatefulWidget {
  final Function(String) onSearch;
  final List<String>? recentSearches;
  final List<String>? trendingItems;
  final List<String>? personalizedRecommendations;

  const DynamicSearchWidget({
    super.key,
    required this.onSearch,
    this.recentSearches,
    this.trendingItems,
    this.personalizedRecommendations,
  });

  @override
  ConsumerState<DynamicSearchWidget> createState() => _DynamicSearchWidgetState();
}

class _DynamicSearchWidgetState extends ConsumerState<DynamicSearchWidget> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: MobileColors.darkBg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Search Input
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: TextField(
              controller: _searchController,
              style: GoogleFonts.inter(
                color: MobileColors.darkText,
                fontSize: 16,
              ),
              decoration: InputDecoration(
                hintText: 'Search workouts, trainers, classes...',
                hintStyle: GoogleFonts.inter(
                  color: MobileColors.darkText3,
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: MobileColors.darkText3,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear_rounded,
                          color: MobileColors.darkText3,
                        ),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _isSearching = false;
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: MobileColors.darkSurface2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _isSearching = value.isNotEmpty;
                });
              },
              onSubmitted: (value) {
                if (value.isNotEmpty) {
                  widget.onSearch(value);
                }
              },
            ),
          ),

          // Dynamic Suggestions (only shown when not actively searching)
          if (!_isSearching) ...[
            const SizedBox(height: 16),
            
            // Recent Searches
            if (widget.recentSearches != null && widget.recentSearches!.isNotEmpty)
              _SearchSection(
                title: 'Recent Searches',
                icon: Icons.history_rounded,
                items: widget.recentSearches!,
                onTap: (item) {
                  _searchController.text = item;
                  widget.onSearch(item);
                  setState(() => _isSearching = true);
                },
              ),

            // Trending Items
            if (widget.trendingItems != null && widget.trendingItems!.isNotEmpty)
              _SearchSection(
                title: 'Trending',
                icon: Icons.trending_up_rounded,
                items: widget.trendingItems!,
                onTap: (item) {
                  _searchController.text = item;
                  widget.onSearch(item);
                  setState(() => _isSearching = true);
                },
              ),

            // Personalized Recommendations
            if (widget.personalizedRecommendations != null && 
                widget.personalizedRecommendations!.isNotEmpty)
              _SearchSection(
                title: 'For You',
                icon: Icons.person_rounded,
                items: widget.personalizedRecommendations!,
                onTap: (item) {
                  _searchController.text = item;
                  widget.onSearch(item);
                  setState(() => _isSearching = true);
                },
              ),
          ],
        ],
      ),
    );
  }
}

class _SearchSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<String> items;
  final Function(String) onTap;

  const _SearchSection({
    required this.title,
    required this.icon,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: MobileColors.primary, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.inter(
                  color: MobileColors.darkText,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items.map((item) {
              return AnimatedTapCard(
                onTap: () => onTap(item),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: MobileColors.darkSurface2,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: MobileColors.darkBorder,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    item,
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText3,
                      fontSize: 12,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
