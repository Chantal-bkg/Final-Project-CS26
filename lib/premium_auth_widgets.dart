import 'package:flutter/material.dart';
import 'app_widgets.dart';
import 'app_theme.dart';
import 'premium_widgets.dart';

// ==================== PREMIUM AUTH SHEET ====================

class PremiumAuthSheet extends StatelessWidget {
  final String topTag;
  final String title;
  final String subtitle;
  final Widget child;

  const PremiumAuthSheet({
    required this.topTag,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.brandSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.brandLine, width: 0.8),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tag badge
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.brandPrimarySoft,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: AppColors.brandLine, width: 0.5),
            ),
            child: Text(
              topTag,
              style: AppTextStyles.metaSmall.copyWith(
                color: AppColors.brandPrimaryDark,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          
          // Title
          Text(title, style: AppTextStyles.pageTitle),
          const SizedBox(height: AppSpacing.md),
          
          // Subtitle
          Text(
            subtitle,
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: AppSpacing.xxl),
          
          // Content
          child,
        ],
      ),
    );
  }
}

// Backward compatibility
class _AuthSheet extends PremiumAuthSheet {
  const _AuthSheet({
    required super.topTag,
    required super.title,
    required super.subtitle,
    required super.child,
  });
}

// ==================== PREMIUM AUTH FIELD ====================

class PremiumAuthField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData prefixIcon;
  final bool obscureText;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;

  const PremiumAuthField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    this.obscureText = false,
    this.suffix,
    this.keyboardType,
    this.validator,
    this.onChanged,
  });

  @override
  State<PremiumAuthField> createState() => _PremiumAuthFieldState();
}

class _PremiumAuthFieldState extends State<PremiumAuthField> {
  late FocusNode _focusNode;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _validate() {
    if (widget.validator != null) {
      final error = widget.validator!(widget.controller.text);
      setState(() => _errorText = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTextStyles.label,
        ),
        const SizedBox(height: AppSpacing.xs),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            boxShadow: AppShadows.input,
          ),
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            obscureText: widget.obscureText,
            keyboardType: widget.keyboardType,
            validator: widget.validator,
            onChanged: (value) {
              setState(() {});
              widget.onChanged?.call(value);
              if (_errorText != null) _validate();
            },
            onEditingComplete: _validate,
            style: AppTextStyles.body,
            decoration: InputDecoration(
              hintText: widget.hint,
              prefixIcon: Icon(widget.prefixIcon, size: 20),
              suffixIcon: widget.suffix,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              errorText: _errorText,
            ),
          ),
        ),
        if (_errorText != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            _errorText!,
            style: TextStyle(
              color: AppColors.brandDanger,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}

// Backward compatibility
class _AuthField extends PremiumAuthField {
  const _AuthField({
    required super.controller,
    required super.label,
    required super.hint,
    required super.prefixIcon,
    super.obscureText = false,
    super.suffix,
    super.keyboardType,
    super.validator,
  });
}

// ==================== PREMIUM AUTH SECTION LABEL ====================

class PremiumAuthSectionLabel extends StatelessWidget {
  final String label;

  const PremiumAuthSectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppTextStyles.label,
    );
  }
}

// Backward compatibility
class _AuthSectionLabel extends PremiumAuthSectionLabel {
  const _AuthSectionLabel(super.label);
}

// ==================== PREMIUM AUTH INFO PANEL ====================

class PremiumAuthInfoPanel extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const PremiumAuthInfoPanel({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.cardTitle),
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            style: AppTextStyles.meta,
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

// Backward compatibility
class _AuthInfoPanel extends PremiumAuthInfoPanel {
  const _AuthInfoPanel({
    required super.title,
    required super.subtitle,
    required super.child,
  });
}

// ==================== PREMIUM DEMO TILE ====================

class PremiumDemoTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const PremiumDemoTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.brandSurface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.brandLine, width: 0.8),
            boxShadow: AppShadows.input,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: color.withValues(alpha: 0.25),
                    width: 0.8,
                  ),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.cardTitle),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      subtitle,
                      style: AppTextStyles.meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.brandMuted,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Backward compatibility
class _AuthDemoTile extends PremiumDemoTile {
  const _AuthDemoTile({
    required super.title,
    required super.subtitle,
    required super.icon,
    required super.color,
    required super.onTap,
  });
}

// ==================== PREMIUM ROLE SELECTOR ====================

class PremiumRoleSelector extends StatelessWidget {
  final List<Map<String, dynamic>> roles;
  final String? selectedRole;
  final ValueChanged<String> onSelected;

  const PremiumRoleSelector({
    required this.roles,
    required this.selectedRole,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final role in roles) ...[
            _RoleButton(
              title: role['label'] as String,
              description: role['description'] as String,
              icon: role['icon'] as IconData,
              color: role['color'] as Color,
              isSelected: selectedRole == role['value'],
              onTap: () => onSelected(role['value'] as String),
            ),
            const SizedBox(width: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class _RoleButton extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleButton({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Container(
          width: 140,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color:
                isSelected ? color.withValues(alpha: 0.12) : AppColors.brandSurface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: isSelected ? color : AppColors.brandLine,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected ? AppShadows.card : [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(title, style: AppTextStyles.cardTitle),
              const SizedBox(height: AppSpacing.xs),
              Text(
                description,
                style: AppTextStyles.metaSmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Backward compatibility
class _AuthRoleSelector extends PremiumRoleSelector {
  const _AuthRoleSelector({
    required super.roles,
    required super.selectedRole,
    required super.onSelected,
  });
}

// ==================== PREMIUM CHECKBOX ====================

class PremiumCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;
  final TextStyle? labelStyle;

  const PremiumCheckbox({
    required this.value,
    required this.onChanged,
    required this.label,
    this.labelStyle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: value ? AppColors.brandPrimary : Colors.transparent,
              border: Border.all(
                color: value ? AppColors.brandPrimary : AppColors.brandLine,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: value
                ? const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 16,
                  )
                : null,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              label,
              style: labelStyle ?? AppTextStyles.body,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== PREMIUM ACTION BUTTON ====================

class PremiumAuthActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isDanger;

  const PremiumAuthActionButton({
    required this.label,
    this.icon,
    required this.onPressed,
    this.isLoading = false,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: PremiumButton(
        label: label,
        icon: icon,
        onPressed: isLoading ? null : onPressed,
        isLoading: isLoading,
      ),
    );
  }
}

// Backward compatibility
class _AuthPrimaryActionButton extends PremiumAuthActionButton {
  const _AuthPrimaryActionButton({
    required super.label,
    required super.icon,
    required super.onPressed,
    super.isLoading = false,
  });
}

// ==================== PREMIUM BOTTOM PROMPT ====================

class PremiumAuthBottomPrompt extends StatelessWidget {
  final String prompt;
  final String action;
  final VoidCallback onTap;

  const PremiumAuthBottomPrompt({
    required this.prompt,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        children: [
          Text(
            prompt,
            style: AppTextStyles.bodySmall,
          ),
          GestureDetector(
            onTap: onTap,
            child: Text(
              action,
              style: AppTextStyles.body.copyWith(
                color: AppColors.brandPrimaryDark,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Backward compatibility
class _AuthBottomPrompt extends PremiumAuthBottomPrompt {
  const _AuthBottomPrompt({
    required super.prompt,
    required super.action,
    required super.onTap,
  });
}
