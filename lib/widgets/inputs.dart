import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import 'feedback.dart';

/// The three field looks from the mockups.
enum FieldVariant {
  /// Decision title: white, pink outline, fully rounded.
  title,

  /// Option name: lavender pill with a remove button.
  option,

  /// Criterion name: white, lavender outline, rounded rectangle.
  criterion,
}

/// A text field styled like the mockups, with the error look built in:
/// pink-tinted background, thicker pink border, and an alert icon + message
/// underneath.
///
/// The field keeps its own controller; pass the current [value] and listen to
/// [onChanged]. [onTouched] fires the first time the field loses focus, so
/// errors can wait until the user has finished typing.
class EenieTextField extends StatefulWidget {
  const EenieTextField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.variant = FieldVariant.option,
    this.hint,
    this.error,
    this.maxLength,
    this.trailing,
    this.onTouched,
    this.showErrorBelow = true,
    this.textInputAction = TextInputAction.next,
  });

  final String value;
  final ValueChanged<String> onChanged;

  /// What TalkBack reads for the field, e.g. "Option 2 name".
  final String semanticLabel;

  final FieldVariant variant;
  final String? hint;

  /// Error message, or null when the field is fine.
  final String? error;

  /// Characters allowed (the field stops accepting input beyond this).
  final int? maxLength;

  /// Widget inside the field on the right (the option remove button).
  final Widget? trailing;

  final VoidCallback? onTouched;

  /// Set false when a parent shows the error itself (criterion rows).
  final bool showErrorBelow;

  final TextInputAction textInputAction;

  @override
  State<EenieTextField> createState() => _EenieTextFieldState();
}

class _EenieTextFieldState extends State<EenieTextField> {
  late final TextEditingController _controller = TextEditingController(text: widget.value);
  final FocusNode _focus = FocusNode();
  bool _hadFocus = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (_focus.hasFocus) {
      _hadFocus = true;
    } else if (_hadFocus) {
      widget.onTouched?.call();
    }
    setState(() {});
  }

  @override
  void didUpdateWidget(EenieTextField old) {
    super.didUpdateWidget(old);
    // Only overwrite the text when it really changed from outside,
    // so the cursor doesn't jump while the user types.
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocusChange)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.error != null;
    final focused = _focus.hasFocus;

    final (Color fill, Color border, double borderWidth, double radius) = switch (widget.variant) {
      FieldVariant.title => (AppColors.white, AppColors.pink, AppDimens.borderStrong, 30.0),
      FieldVariant.option => (AppColors.lavender, AppColors.lavenderBorder, AppDimens.borderThin, 30.0),
      FieldVariant.criterion => (AppColors.white, AppColors.lavenderLine, AppDimens.borderField, AppDimens.radiusField),
    };

    final decoration = BoxDecoration(
      color: hasError ? AppColors.errorTint : fill,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: hasError ? AppColors.pink : (focused ? AppColors.purple : border),
        width: hasError || focused ? AppDimens.borderStrong : borderWidth,
      ),
    );

    final horizontalStart = widget.variant == FieldVariant.criterion ? 14.0 : 22.0;

    final field = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      constraints: const BoxConstraints(minHeight: AppDimens.fieldMinHeight),
      decoration: decoration,
      padding: EdgeInsets.only(left: horizontalStart, right: widget.trailing == null ? horizontalStart : 4),
      child: Row(
        children: [
          Expanded(
            child: MergeSemantics(
              child: Semantics(
                label: widget.semanticLabel,
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  onChanged: widget.onChanged,
                  textInputAction: widget.textInputAction,
                  textCapitalization: TextCapitalization.sentences,
                  style: widget.variant == FieldVariant.option
                      ? AppTextStyles.input
                      : AppTextStyles.input.copyWith(fontSize: 17),
                  inputFormatters: [
                    if (widget.maxLength != null) LengthLimitingTextInputFormatter(widget.maxLength),
                  ],
                  decoration: _plainDecoration(widget.hint),
                ),
              ),
            ),
          ),
          if (widget.trailing != null) widget.trailing!,
        ],
      ),
    );

    if (!widget.showErrorBelow || !hasError) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [field, FieldErrorText(widget.error!)],
    );
  }

  /// A borderless decoration: the surrounding container draws the look.
  static InputDecoration _plainDecoration(String? hint) => InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.input.copyWith(color: AppColors.textMuted, fontSize: 17),
        filled: false,
        isDense: true,
        constraints: const BoxConstraints(),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        counterText: '',
      );
}

/// Circled ✕ button (48dp). Pass a null [onPressed] at the minimum count.
class RemoveButton extends StatelessWidget {
  const RemoveButton({super.key, required this.itemLabel, required this.onPressed, this.size = 30});

  /// Used in the TalkBack label, e.g. "Remove Budget pick".
  final String itemLabel;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: onPressed == null ? '$itemLabel can’t be removed' : 'Remove $itemLabel',
      iconSize: size,
      color: AppColors.purple,
      disabledColor: AppColors.disabled,
      constraints: const BoxConstraints.tightFor(width: AppDimens.minTouchTarget, height: AppDimens.minTouchTarget),
      padding: EdgeInsets.zero,
      icon: const Icon(Icons.highlight_off_rounded),
    );
  }
}

/// "Your options (2–6)" with a "3 / 6" counter on the right.
class ListHeading extends StatelessWidget {
  const ListHeading({super.key, required this.title, required this.rule, required this.count, required this.max});

  final String title;

  /// Shown in brackets, e.g. "2–6".
  final String rule;
  final int count;
  final int max;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text.rich(
                TextSpan(
                  text: '$title ',
                  style: AppTextStyles.sectionHeading,
                  children: [TextSpan(text: '($rule)', style: AppTextStyles.caption.copyWith(fontSize: 13.5))],
                ),
              ),
            ),
          ),
          Semantics(
            label: '$count of $max used',
            excludeSemantics: true,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(999)),
              child: Text('$count / $max', style: AppTextStyles.caption.copyWith(color: AppColors.text)),
            ),
          ),
        ],
      ),
    );
  }
}

/// "− 40% +" stepper. A null callback greys out that button.
class WeightStepper extends StatelessWidget {
  const WeightStepper({
    super.key,
    required this.weight,
    required this.criterionLabel,
    required this.onDecrease,
    required this.onIncrease,
  });

  final int weight;
  final String criterionLabel;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    Widget circleButton(IconData icon, VoidCallback? onTap, Color color, String label) => Semantics(
          button: true,
          enabled: onTap != null,
          label: label,
          excludeSemantics: true,
          child: InkResponse(
            onTap: onTap,
            radius: 24,
            child: SizedBox.square(
              dimension: AppDimens.minTouchTarget,
              child: Center(
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: onTap == null ? AppColors.disabled : color),
                  child: Icon(icon, size: 20, color: AppColors.white),
                ),
              ),
            ),
          ),
        );

    return Container(
      // 148 is the design width; it may grow so two 48dp touch targets and
      // "100%" always fit (a fixed width overflowed by ~6px).
      constraints: const BoxConstraints(minWidth: 148, minHeight: AppDimens.fieldMinHeight),
      decoration: BoxDecoration(
        color: AppColors.lavender,
        borderRadius: BorderRadius.circular(AppDimens.radiusField),
        border: Border.all(color: AppColors.lavenderBorder, width: AppDimens.borderThin),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          circleButton(Icons.remove_rounded, onDecrease, AppColors.lavenderBorder, 'Decrease $criterionLabel weight'),
          Semantics(
            label: '$criterionLabel weight $weight percent',
            liveRegion: true,
            excludeSemantics: true,
            child: Text('$weight%', style: AppTextStyles.input),
          ),
          circleButton(Icons.add_rounded, onIncrease, AppColors.purple, 'Increase $criterionLabel weight'),
        ],
      ),
    );
  }
}

/// A full criterion row: name field, weight stepper, remove button, and the
/// name error underneath the whole row.
class CriterionRow extends StatelessWidget {
  const CriterionRow({
    super.key,
    required this.name,
    required this.weight,
    required this.index,
    required this.onNameChanged,
    required this.onDecrease,
    required this.onIncrease,
    required this.onRemove,
    this.error,
    this.onTouched,
  });

  final String name;
  final int weight;

  /// 1-based position, used in TalkBack labels when the name is still empty.
  final int index;
  final ValueChanged<String> onNameChanged;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;
  final VoidCallback? onRemove;
  final String? error;
  final VoidCallback? onTouched;

  @override
  Widget build(BuildContext context) {
    final label = name.trim().isEmpty ? 'criterion $index' : name.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: EenieTextField(
                value: name,
                onChanged: onNameChanged,
                onTouched: onTouched,
                semanticLabel: 'Criterion $index name',
                variant: FieldVariant.criterion,
                hint: 'Criterion',
                error: error,
                showErrorBelow: false,
              ),
            ),
            const SizedBox(width: 6),
            WeightStepper(
              weight: weight,
              criterionLabel: label,
              onDecrease: onDecrease,
              onIncrease: onIncrease,
            ),
            RemoveButton(itemLabel: label, onPressed: onRemove, size: 28),
          ],
        ),
        if (error != null) FieldErrorText(error!),
      ],
    );
  }
}
