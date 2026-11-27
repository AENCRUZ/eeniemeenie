/// Input rules agreed in the approved UI/UX design.
///
/// Every screen and every validation check reads these values, so a rule only
/// ever needs to change in one place.
abstract final class AppLimits {
  // Options
  static const int minOptions = 2;
  static const int maxOptions = 6;

  // Criteria
  static const int minCriteria = 1;
  static const int maxCriteria = 6;

  // Weights (percent)
  static const int weightStep = 5;
  static const int minWeight = 5;
  static const int maxWeight = 100;
  static const int requiredWeightTotal = 100;

  // Ratings
  static const int minRating = 1;
  static const int maxRating = 5;

  // Text lengths (characters, after trimming)
  static const int maxDecisionTitleLength = 40;
  static const int maxNameLength = 25;
}
