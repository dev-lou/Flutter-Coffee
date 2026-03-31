class TierCalculator {
  static String calculate(int points) {
    if (points >= 500) return 'Platinum';
    if (points >= 200) return 'Gold';
    return 'Bronze';
  }

  static int pointsToNextTier(int points) {
    if (points >= 500) return 0;
    if (points >= 200) return 500 - points;
    return 200 - points;
  }

  static double tierProgress(int points) {
    if (points >= 500) return 1.0;
    if (points >= 200) return (points - 200) / 300;
    return points / 200;
  }
}
