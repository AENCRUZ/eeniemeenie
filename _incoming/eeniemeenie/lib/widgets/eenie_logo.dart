import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// The two-colour "EenieMeenie" wordmark with its soft drop shadow.
class EenieLogo extends StatelessWidget {
  const EenieLogo({super.key, this.large = false});

  /// `true` on Home and Splash (40px), `false` in screen headers (28px).
  final bool large;

  @override
  Widget build(BuildContext context) {
    final base = (large ? AppTextStyles.logoLarge : AppTextStyles.logoSmall).copyWith(
      shadows: const [
        Shadow(color: Color(0x73140E28), offset: Offset(0, 3)),
      ],
    );

    return Semantics(
      label: 'EenieMeenie',
      header: true,
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: 'Eenie', style: base.copyWith(color: AppColors.pink)),
            TextSpan(text: 'Meenie', style: base.copyWith(color: AppColors.logoMeenie)),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
