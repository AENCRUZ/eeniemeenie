import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:eeniemeenie/core/app_limits.dart';
import 'package:eeniemeenie/main.dart';
import 'helpers/history_helpers.dart';
import 'package:eeniemeenie/theme/app_colors.dart';
import 'package:eeniemeenie/widgets/eenie_logo.dart';

void main() {
  testWidgets('App starts and shows the EenieMeenie logo', (tester) async {
    await tester.pumpWidget(EenieMeenieApp(showSplash: false, historyStore: MemoryHistoryStore()));
    expect(find.byType(EenieLogo), findsOneWidget);
  });

  test('Official brand colours match the design specification', () {
    expect(AppColors.darkPurple, const Color(0xFF3D365C));
    expect(AppColors.purple, const Color(0xFF7C4585));
    expect(AppColors.pink, const Color(0xFFC95792));
    expect(AppColors.yellow, const Color(0xFFF8B55F));
  });

  test('Input limits match the approved design', () {
    expect(AppLimits.minOptions, 2);
    expect(AppLimits.maxOptions, 6);
    expect(AppLimits.minCriteria, 1);
    expect(AppLimits.maxCriteria, 6);
    expect(AppLimits.requiredWeightTotal % AppLimits.weightStep, 0);
  });
}
