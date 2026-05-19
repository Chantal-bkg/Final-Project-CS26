import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'premium_widgets.dart';

typedef DumuniPrimaryButton = PremiumButton;
typedef DumuniSecondaryButton = SecondaryButton;

class DumuniScaffold extends StatelessWidget {
  final String? title;
  final Widget body;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final Widget? floatingActionButton;
  final bool centerTitle;
  final bool showBackButton;
  final VoidCallback? onBackPressed;

  const DumuniScaffold({
    super.key,
    this.title,
    required this.body,
    this.actions,
    this.bottom,
    this.floatingActionButton,
    this.centerTitle = false,
    this.showBackButton = false,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCanvas,
      appBar: title == null
          ? null
          : AppBar(
              title: Text(title!),
              centerTitle: centerTitle,
              actions: actions,
              bottom: bottom,
              leading: showBackButton
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: onBackPressed ?? () => Navigator.pop(context),
                    )
                  : null,
            ),
      body: body,
      floatingActionButton: floatingActionButton,
    );
  }
}

class PremiumCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final double elevation;
  final Clip clipBehavior;

  const PremiumCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.margin,
    this.onTap,
    this.backgroundColor = AppColors.brandSurface,
    this.elevation = 0,
    this.clipBehavior = Clip.none,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      margin: margin,
      padding: padding,
      clipBehavior: clipBehavior,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.brandLine, width: 0.5),
        boxShadow: elevation > 0 ? AppShadows.card : [],
      ),
      child: child,
    );

    if (onTap == null) {
      return card;
    }

    return _Pressable(onTap: onTap, child: card);
  }
}

class DumuniCard extends PremiumCard {
  const DumuniCard({
    super.key,
    required super.child,
    super.padding,
    super.margin,
    super.onTap,
    super.backgroundColor,
    super.elevation,
    super.clipBehavior,
  });
}

class PremiumSearchBar extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final VoidCallback? onSearch;

  const PremiumSearchBar({
    super.key,
    required this.controller,
    this.hintText = 'Rechercher...',
    this.onChanged,
    this.onClear,
    this.onSearch,
  });

  @override
  State<PremiumSearchBar> createState() => _PremiumSearchBarState();
}

class _PremiumSearchBarState extends State<PremiumSearchBar> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppShadows.input,
      ),
      child: TextField(
        controller: widget.controller,
        onChanged: widget.onChanged,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => widget.onSearch?.call(),
        style: AppTextStyles.body,
        decoration: InputDecoration(
          hintText: widget.hintText,
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          suffixIcon: widget.controller.text.isNotEmpty
              ? IconButton(
                  tooltip: 'Effacer',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    widget.controller.clear();
                    widget.onClear?.call();
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: const BorderSide(color: AppColors.brandLine),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: const BorderSide(color: AppColors.brandLine),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: const BorderSide(
              color: AppColors.brandPrimary,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

class DumuniSearchBar extends PremiumSearchBar {
  const DumuniSearchBar({
    super.key,
    required super.controller,
    required super.hintText,
    super.onChanged,
    super.onClear,
    super.onSearch,
  });
}

class PremiumFilterChips extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  const PremiumFilterChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final option in options) ...[
            ChoiceChip(
              label: Text(option),
              selected: option == selected,
              onSelected: (_) => onSelected(option),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class DumuniFilterChips extends PremiumFilterChips {
  const DumuniFilterChips({
    super.key,
    required super.options,
    required super.selected,
    required super.onSelected,
  });
}

class DumuniFilterMenu extends StatelessWidget {
  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onSelected;
  final IconData icon;

  const DumuniFilterMenu({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onSelected,
    this.icon = Icons.tune_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.brandSurface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.brandLine),
        boxShadow: AppShadows.input,
      ),
      child: PopupMenuButton<String>(
        initialValue: value,
        tooltip: label,
        onSelected: onSelected,
        color: AppColors.brandSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        itemBuilder: (context) => [
          for (final option in options)
            PopupMenuItem<String>(
              value: option,
              child: Row(
                children: [
                  Icon(
                    option == value
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 18,
                    color: option == value
                        ? AppColors.brandPrimary
                        : AppColors.brandMuted,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      option,
                      style: option == value
                          ? AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w700,
                            )
                          : AppTextStyles.body,
                    ),
                  ),
                ],
              ),
            ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: AppColors.brandPrimaryDark),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '$label: $value',
                style: AppTextStyles.bodySmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: AppColors.brandMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PremiumBottomSheet extends StatelessWidget {
  final String? title;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool isDismissible;

  const PremiumBottomSheet({
    super.key,
    this.title,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
    this.isDismissible = true,
  });

  static Future<T?> show<T>(
    BuildContext context, {
    String? title,
    required Widget child,
    bool isDismissible = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: isDismissible,
      backgroundColor: Colors.transparent,
      builder: (_) => PremiumBottomSheet(
        title: title,
        isDismissible: isDismissible,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        decoration: const BoxDecoration(
          color: AppColors.brandSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        ),
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.brandLine,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              if (title != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Text(title!, style: AppTextStyles.sectionTitle),
              ],
              const SizedBox(height: AppSpacing.lg),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class DumuniBottomSheet extends PremiumBottomSheet {
  const DumuniBottomSheet({
    super.key,
    super.title,
    required super.child,
    super.padding = const EdgeInsets.all(AppSpacing.xxl),
  });

  static Future<T?> show<T>(
    BuildContext context, {
    String? title,
    required Widget child,
    bool isDismissible = true,
  }) {
    return PremiumBottomSheet.show<T>(
      context,
      title: title,
      child: child,
      isDismissible: isDismissible,
    );
  }
}

class DumuniEmptyState extends EmptyState {
  const DumuniEmptyState({
    super.key,
    required super.icon,
    required super.title,
    required super.message,
    super.actionLabel,
    super.onAction,
  });
}

class DumuniSkeletonList extends StatelessWidget {
  final int itemCount;
  final EdgeInsetsGeometry padding;

  const DumuniSkeletonList({
    super.key,
    this.itemCount = 3,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: padding,
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.lg),
      itemBuilder: (_, __) => const _SkeletonCard(),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      padding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          _SkeletonBlock(height: 168, width: double.infinity),
          Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SkeletonBlock(height: 18, width: 180),
                SizedBox(height: AppSpacing.sm),
                _SkeletonBlock(height: 12, width: 140),
                SizedBox(height: AppSpacing.md),
                _SkeletonBlock(height: 12, width: double.infinity),
                SizedBox(height: AppSpacing.sm),
                _SkeletonBlock(height: 12, width: 120),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  final double height;
  final double width;

  const _SkeletonBlock({
    required this.height,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        gradient: AppGradients.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    );
  }
}

class _Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _Pressable({
    required this.child,
    this.onTap,
  });

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown:
          widget.onTap == null ? null : (_) => setState(() => _pressed = true),
      onTapCancel:
          widget.onTap == null ? null : () => setState(() => _pressed = false),
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            },
      child: AnimatedScale(
        duration: AppDurations.fast,
        curve: AppCurves.easeOutSmooth,
        scale: _pressed ? 0.985 : 1,
        child: widget.child,
      ),
    );
  }
}
