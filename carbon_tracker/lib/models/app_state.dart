import 'package:flutter/material.dart';
import 'models.dart';

class AppState extends ChangeNotifier {
  String userName = '';
  int householdMembers = 1;
  bool isLoggedIn = false;
  String userEmail = '';

  List<DailyLog> logs = [];
  EnergyData energyData = EnergyData();
  List<FlightData> flights = [];

  // ── Date helpers ─────────────────────────────────────────────────────────

  static String dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String get todayDateStr => dateKey(DateTime.now());

  DailyLog? get todayLog {
    final key = todayDateStr;
    try {
      return logs.firstWhere((l) => l.date == key);
    } catch (_) {
      return null;
    }
  }

  // ── Auth ─────────────────────────────────────────────────────────────────

  void setUser(String name, int members) {
    userName = name.isEmpty ? 'Friend' : name;
    householdMembers = members;
    notifyListeners();
  }

  void login(String email) {
    userEmail = email;
    isLoggedIn = true;
    _unlockAchievement('first_steps');
    notifyListeners();
  }

  // ── Data saving ──────────────────────────────────────────────────────────

  void saveDailyLog(DailyLog log) {
    final idx = logs.indexWhere((l) => l.date == log.date);
    if (idx >= 0) {
      logs[idx] = log;
    } else {
      logs.add(log);
    }
    _checkAchievements();
    notifyListeners();
  }

  void saveEnergyData(EnergyData data) {
    energyData = data;
    notifyListeners();
  }

  void addFlight(FlightData flight) {
    flights.add(flight);
    notifyListeners();
  }

  // ── Carbon aggregations ──────────────────────────────────────────────────

  /// Total carbon for the current period (week or month) including energy
  double totalCarbonForPeriod(int days) {
    double total = 0;
    final now = DateTime.now();
    for (int i = 0; i < days; i++) {
      final d = now.subtract(Duration(days: i));
      final key = dateKey(d);
      try {
        final log = logs.firstWhere((l) => l.date == key);
        total += log.totalCarbon;
      } catch (_) {}
    }
    // Add energy (spread daily) and flights in period
    total += energyData.carbonPerDay * days;
    for (final f in flights) {
      final fDate = DateTime.tryParse(f.date);
      if (fDate != null) {
        final diff = now.difference(fDate).inDays;
        if (diff >= 0 && diff < days) {
          total += f.carbonKg;
        }
      }
    }
    return total;
  }

  double get weeklyCarbon => totalCarbonForPeriod(7);
  double get monthlyCarbon => totalCarbonForPeriod(30);

  /// Average kg CO2 per logged day (transport + diet only, no energy)
  double get avgPerDay {
    if (logs.isEmpty) return 0;
    final sum = logs.fold(0.0, (acc, l) => acc + l.totalCarbon);
    return sum / logs.length;
  }

  /// Lowest single-day carbon logged
  double get bestDay {
    if (logs.isEmpty) return 0;
    return logs.map((l) => l.totalCarbon).reduce((a, b) => a < b ? a : b);
  }

  // ── Streaks ──────────────────────────────────────────────────────────────

  int get currentStreak {
    int streak = 0;
    final now = DateTime.now();
    for (int i = 0; i < 365; i++) {
      final key = dateKey(now.subtract(Duration(days: i)));
      if (logs.any((l) => l.date == key)) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  int get plasticFreeStreak {
    int streak = 0;
    final now = DateTime.now();
    for (int i = 0; i < 365; i++) {
      final key = dateKey(now.subtract(Duration(days: i)));
      try {
        final log = logs.firstWhere((l) => l.date == key);
        if (log.plasticGrams == 0) {
          streak++;
        } else {
          break;
        }
      } catch (_) {
        break;
      }
    }
    return streak;
  }

  // ── Habit stats ──────────────────────────────────────────────────────────

  int get totalHabitsThisWeek {
    int total = 0;
    final now = DateTime.now();
    for (int i = 0; i < 7; i++) {
      final key = dateKey(now.subtract(Duration(days: i)));
      try {
        final log = logs.firstWhere((l) => l.date == key);
        total += log.completedHabits.length;
      } catch (_) {}
    }
    return total;
  }

  // ── Carbon breakdown percentages ─────────────────────────────────────────

  double _totalLoggedCarbon() {
    if (logs.isEmpty) return 0;
    return logs.fold(0.0, (acc, l) => acc + l.totalCarbon);
  }

  double get transportPercent {
    final total = _totalLoggedCarbon();
    if (total == 0) return 0;
    final t = logs.fold(0.0, (acc, l) => acc + l.carbonFromTransport);
    return t / total;
  }

  double get dietPercent {
    final total = _totalLoggedCarbon();
    if (total == 0) return 0;
    final d = logs.fold(0.0, (acc, l) => acc + l.carbonFromDiet);
    return d / total;
  }

  double get energyPercent {
    final wc = weeklyCarbon;
    if (wc == 0) return 0;
    return (energyData.carbonPerDay * 7) / wc;
  }

  double get flightsPercent {
    final wc = weeklyCarbon;
    if (wc == 0 || flights.isEmpty) return 0;
    final now = DateTime.now();
    double flightCarbon = 0;
    for (final f in flights) {
      final fd = DateTime.tryParse(f.date);
      if (fd != null && now.difference(fd).inDays < 7) {
        flightCarbon += f.carbonKg;
      }
    }
    return flightCarbon / wc;
  }

  // ── Plastic totals ───────────────────────────────────────────────────────

  int get totalPlasticGrams {
    if (logs.isEmpty) return 0;
    return logs.fold(0, (acc, l) => acc + l.plasticGrams);
  }

  int get totalPlasticAvoided {
    if (logs.isEmpty) return 0;
    return logs.fold(0, (acc, l) => acc + l.plasticAvoided);
  }

  // ── AI Recommendations (dynamic, based on actual data) ───────────────────

  List<Map<String, String>> get aiRecommendations {
    final recs = <Map<String, String>>[];

    // Highest carbon source
    if (logs.isNotEmpty) {
      final avgTransport = logs.fold(0.0, (a, l) => a + l.carbonFromTransport) / logs.length;
      final avgDiet = logs.fold(0.0, (a, l) => a + l.carbonFromDiet) / logs.length;

      if (avgTransport > avgDiet) {
        recs.add({
          'icon': '🚌',
          'title': 'Switch to public transport',
          'tag': 'CARBON · TRANSPORT',
          'impact': '-${(avgTransport * 0.53).toStringAsFixed(1)}\nkg CO₂',
          'color': 'blue',
        });
      } else {
        recs.add({
          'icon': '🥗',
          'title': 'Try more plant-based meals this week',
          'tag': 'CARBON · DIET',
          'impact': '-${(avgDiet * 0.40).toStringAsFixed(1)}\nkg CO₂',
          'color': 'green',
        });
      }
    }

    if (totalPlasticGrams > 0) {
      recs.add({
        'icon': '🚫',
        'title': 'Build a plastic-free habit streak',
        'tag': 'PLASTIC · PLASTIC',
        'impact': '-${(totalPlasticGrams * 0.3).toStringAsFixed(0)}\ng plastic',
        'color': 'orange',
      });
    }

    if (totalHabitsThisWeek < 3) {
      recs.add({
        'icon': '✅',
        'title': 'Complete daily habit checklist for easy wins',
        'tag': 'CARBON · HABITS',
        'impact': '-8\nkg CO₂',
        'color': 'purple',
      });
    }

    if (energyData.electricityKwh > 0) {
      recs.add({
        'icon': '💡',
        'title': 'Turn off lights and unplug devices when not in use',
        'tag': 'CARBON · ENERGY',
        'impact': '-2\nkg CO₂',
        'color': 'orange',
      });
    }

    if (recs.isEmpty) {
      recs.add({
        'icon': '🌍',
        'title': 'Log your first daily activity to get recommendations',
        'tag': 'CARBON · GENERAL',
        'impact': 'Start\nnow',
        'color': 'green',
      });
    }

    return recs.take(3).toList();
  }

  // ── Achievements ─────────────────────────────────────────────────────────

  final List<Achievement> achievements = [
    Achievement(id: 'first_steps', title: 'First Steps', description: 'Complete your profile', emoji: '🌱'),
    Achievement(id: 'week_streak', title: 'Week Streak', description: 'Log 7 days in a row', emoji: '🔥'),
    Achievement(id: 'eco_warrior', title: 'Eco Warrior', description: 'Reduce emissions by 10%', emoji: '🌍'),
    Achievement(id: 'climate_champ', title: 'Climate Champion', description: 'Reduce emissions by 25%', emoji: '🏆'),
    Achievement(id: 'low_carbon', title: 'Low Carbon Day', description: 'Achieve below 10 kg CO₂ in a day', emoji: '👑'),
  ];

  void _unlockAchievement(String id) {
    final idx = achievements.indexWhere((a) => a.id == id);
    if (idx >= 0 && !achievements[idx].earned) {
      achievements[idx].earned = true;
      achievements[idx].earnedDate = _fmtDate(DateTime.now());
    }
  }

  void _checkAchievements() {
    // Week streak
    if (currentStreak >= 7) _unlockAchievement('week_streak');

    // Low carbon day
    if (logs.any((l) => l.totalCarbon < 10)) _unlockAchievement('low_carbon');

    // Eco warrior: best day < 90% of first day
    if (logs.length >= 2) {
      final firstCarbon = logs.first.totalCarbon;
      final latestCarbon = logs.last.totalCarbon;
      if (firstCarbon > 0 && latestCarbon <= firstCarbon * 0.90) {
        _unlockAchievement('eco_warrior');
      }
      if (firstCarbon > 0 && latestCarbon <= firstCarbon * 0.75) {
        _unlockAchievement('climate_champ');
      }
    }
  }

  String _fmtDate(DateTime d) =>
      '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}/${d.year}';
}
