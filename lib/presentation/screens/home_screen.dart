import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/product_controller.dart';
import '../widgets/product_card.dart';
import '../widgets/shimmer_product_card.dart';
import 'product_detail_screen.dart';
import '../../core/theme.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final ProductController pc = Get.find<ProductController>();
  final TextEditingController _searchController = TextEditingController();

  void _showFilterSheet(BuildContext context) {
    FocusScope.of(context).unfocus();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      builder: (ctx) => _FilterSheet(pc: pc),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceColor,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // ── Grid / States ──
            Column(
              children: [
                SizedBox(height: 88.h),
                Expanded(
                  child: Obx(() {
                    final state = pc.loadState;

                    // Loading (initial)
                    if (state == ProductLoadState.loading) {
                      return _shimmerGrid();
                    }

                    // Error
                    if (state == ProductLoadState.error) {
                      return _errorState(context);
                    }

                    // Empty result
                    if (pc.filteredProducts.isEmpty) {
                      return _emptyState(context);
                    }

                    // Products grid — NO pagination tile
                    return RefreshIndicator(
                      color: AppTheme.primaryColor,
                      backgroundColor: Colors.white,
                      onRefresh: () => pc.fetchAll(forceRefresh: true),
                      child: GridView.builder(
                        padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 100.h),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.72,
                          crossAxisSpacing: 16.w,
                          mainAxisSpacing: 16.h,
                        ),
                        itemCount: pc.filteredProducts.length,
                        itemBuilder: (context, index) {
                          final product = pc.filteredProducts[index];
                          return ProductCard(
                            product: product,
                            onTap: () => Get.to(
                                  () => ProductDetailScreen(product: product),
                              transition: Transition.cupertino,
                            ),
                          );
                        },
                      ),
                    );
                  }),
                ),
              ],
            ),

            // ── Floating Glass Search Bar ──
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      border: Border(
                        bottom: BorderSide(
                          color: AppTheme.slateGrey.withOpacity(0.08),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16.r),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                hintText: 'Search products...',
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: AppTheme.slateGrey,
                                ),
                                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                                  valueListenable: _searchController,
                                  builder: (context, value, child) {
                                    return value.text.isNotEmpty
                                        ? IconButton(
                                      icon: Icon(Icons.close_rounded,
                                          color: AppTheme.slateGrey, size: 18.sp),
                                      onPressed: () {
                                        _searchController.clear();
                                        pc.searchProducts('');
                                      },
                                    )
                                        : const SizedBox.shrink();
                                  },
                                ),
                                fillColor: Colors.transparent,
                                contentPadding:
                                EdgeInsets.symmetric(vertical: 14.h),
                              ),
                              onChanged: (val) => pc.searchProducts(val),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        // Filter button with active-dot indicator
                        Obx(() {
                          final active = pc.hasActiveFilter;
                          return GestureDetector(
                            onTap: () => _showFilterSheet(context),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: EdgeInsets.all(14.w),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? AppTheme.primaryColor
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(16.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: (active
                                            ? AppTheme.primaryColor
                                            : Colors.black)
                                            .withOpacity(0.12),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.tune_rounded,
                                    color: active
                                        ? Colors.white
                                        : AppTheme.slateGrey,
                                    size: 24.sp,
                                  ),
                                ),
                                if (active)
                                  Positioned(
                                    top: -3,
                                    right: -3,
                                    child: Container(
                                      width: 12.r,
                                      height: 12.r,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: Colors.white, width: 1.5),
                                      ),
                                      child: Center(
                                        child: Container(
                                          width: 7.r,
                                          height: 7.r,
                                          decoration: const BoxDecoration(
                                            color: AppTheme.primaryColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shimmerGrid() {
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 100.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => const ShimmerProductCard(),
    );
  }

  Widget _errorState(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off_rounded,
                size: 64.sp, color: AppTheme.slateGrey.withOpacity(0.4)),
            SizedBox(height: 16.h),
            Text(
              pc.errorMessage,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: AppTheme.slateGrey),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            ElevatedButton.icon(
              onPressed: () => pc.fetchAll(forceRefresh: true),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded,
              size: 64.sp, color: AppTheme.slateGrey.withOpacity(0.4)),
          SizedBox(height: 16.h),
          Text(
            'No products found.',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: AppTheme.slateGrey),
          ),
          SizedBox(height: 8.h),
          if (pc.hasActiveFilter)
            TextButton.icon(
              onPressed: () {
                _searchController.clear();
                pc.clearFilters();
              },
              icon: const Icon(Icons.filter_alt_off_rounded),
              label: const Text('Clear Filters'),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Filter Bottom Sheet — fully stateful to avoid Obx rebuild issues
// ─────────────────────────────────────────────────────────────
class _FilterSheet extends StatefulWidget {
  final ProductController pc;
  const _FilterSheet({required this.pc});

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _category;
  late String _tag;
  late double _price;

  @override
  void initState() {
    super.initState();
    _category = widget.pc.selectedCategory.value;
    _tag = widget.pc.selectedTag.value;
    _price = widget.pc.maxPrice.value;
  }

  void _apply() {
    widget.pc.setCategoryFilter(_category);
    widget.pc.setTagFilter(_tag);
    widget.pc.setPriceFilter(_price);
    Get.back();
  }

  void _reset() {
    setState(() {
      _category = '';
      _tag = '';
      _price = 0;
    });
    widget.pc.clearFilters();
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final maxP = widget.pc.maxProductPrice;
    final sliderVal = (_price <= 0 || _price >= maxP) ? maxP : _price;

    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 40.h),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                margin: EdgeInsets.only(bottom: 20.h),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Filters',
                    style: Theme.of(context).textTheme.displayMedium),
                IconButton(
                  icon: Icon(Icons.close_rounded, color: AppTheme.slateGrey),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // ── CATEGORY ──
            _label(context, 'Category'),
            SizedBox(height: 8.h),
            _StyledDropdown<String>(
              value: _category.isEmpty ? '' : _category,
              hint: 'All categories',
              items: [
                const DropdownMenuItem(value: '', child: Text('All')),
                ...widget.pc.categories.map((c) => DropdownMenuItem(
                  value: c,
                  child: Text(c.capitalizeFirst ?? c),
                )),
              ],
              onChanged: (val) => setState(() => _category = val ?? ''),
            ),
            SizedBox(height: 20.h),

            // ── TAG ──
            _label(context, 'Tag'),
            SizedBox(height: 8.h),
            _StyledDropdown<String>(
              value: _tag.isEmpty ? '' : _tag,
              hint: 'All tags',
              items: [
                const DropdownMenuItem(value: '', child: Text('All')),
                ...widget.pc.availableTags.map((t) => DropdownMenuItem(
                  value: t,
                  child: Text(t.capitalizeFirst ?? t),
                )),
              ],
              onChanged: (val) => setState(() => _tag = val ?? ''),
            ),
            SizedBox(height: 20.h),


            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _label(context, 'Max Price'),
                Container(
                  padding:
                  EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    _price <= 0
                        ? 'No limit'
                        : '\$${_price.toStringAsFixed(0)}',
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.sp,
                    ),
                  ),
                ),
              ],
            ),
            Slider(
              value: sliderVal,
              min: 0,
              max: maxP > 0 ? maxP : 2000,
              activeColor: AppTheme.primaryColor,
              inactiveColor: AppTheme.slateGrey.withOpacity(0.2),
              onChanged: (val) {
                setState(() {
                  _price = (val >= maxP - 0.01) ? 0 : val;
                });
              },
            ),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('\$0',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontSize: 12.sp)),
                  Text('\$${maxP.toStringAsFixed(0)}',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontSize: 12.sp)),
                ],
              ),
            ),
            SizedBox(height: 32.h),


            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _reset,
                    child: const Text('Reset All'),
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _apply,
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String text) {
    return Text(
      text,
      style: Theme.of(context)
          .textTheme
          .titleLarge
          ?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

class _StyledDropdown<T> extends StatelessWidget {
  final T? value;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final void Function(T?) onChanged;

  const _StyledDropdown({
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppTheme.slateGrey.withOpacity(0.08)),
      ),
      child: DropdownButton<T>(
        value: value,
        hint: Text(hint,
            style: TextStyle(
                color: AppTheme.textSecondaryColor, fontSize: 14.sp)),
        isExpanded: true,
        underline: const SizedBox.shrink(),
        icon: Icon(Icons.keyboard_arrow_down_rounded,
            color: AppTheme.slateGrey),
        items: items,
        onChanged: onChanged,
        style: TextStyle(
          color: AppTheme.textPrimaryColor,
          fontSize: 15.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}