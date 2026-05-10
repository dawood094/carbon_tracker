// ─────────────────────────────────────────────────────────────────────────────
// Carbon Emission Factors (science-based: IPCC / EPA / DEFRA / NEPRA)
// ─────────────────────────────────────────────────────────────────────────────
class EmissionFactors {
  // Transport – kg CO2 per km
  static const double car = 0.192;
  static const double bus = 0.089;
  static const double train = 0.041;

  // Diet – kg CO2 per meal
  static const double mealLow = 0.9;    // plant-based
  static const double mealMedium = 2.0; // veg / poultry
  static const double mealHigh = 3.5;   // meat-heavy

  // Energy – kg CO2 per kWh
  static const double electricity = 0.442; // Pakistan NEPRA grid factor
  static const double gas = 0.202;         // natural gas

  // Flight – kg CO2 per flight hour (economy seat, avg 775 km/hr)
  static const double flightPerHour = 89.0;

  // Plastic – grams per item
  static const int bottleGrams = 25;      // 500 ml PET bottle
  static const int packagingGrams = 18;   // food packaging
  static const int bagGrams = 8;          // single-use bag

  // Plastic avoided – grams per eco-action
  static const int strawAvoided = 2;
  static const int reusableBagAvoided = 8;
  static const int nonPlasticAvoided = 15;
}

// ─────────────────────────────────────────────────────────────────────────────

class DailyLog {
  final String date; // yyyy-MM-dd
  String transportMode;     // 'Car'|'Bus'|'Train'|'Bike'|'Walk'|'None'
  double transportDistance; // km
  String dietType;          // 'Low'|'Medium'|'High'
  int meals;
  List<String> completedHabits;
  int bottlesUsed;
  int packagingUsed;
  int bagsUsed;
  List<String> plasticFreeGoals;

  DailyLog({
    required this.date,
    this.transportMode = 'Car',
    this.transportDistance = 10,
    this.dietType = 'Medium',
    this.meals = 3,
    List<String>? completedHabits,
    this.bottlesUsed = 0,
    this.packagingUsed = 0,
    this.bagsUsed = 0,
    List<String>? plasticFreeGoals,
  })  : completedHabits = completedHabits ?? [],
        plasticFreeGoals = plasticFreeGoals ?? [];

  // ── Carbon ──────────────────────────────────────────────────────────────

  double get carbonFromTransport {
    switch (transportMode) {
      case 'Car':
        return transportDistance * EmissionFactors.car;
      case 'Bus':
        return transportDistance * EmissionFactors.bus;
      case 'Train':
        return transportDistance * EmissionFactors.train;
      default:
        return 0;
    }
  }

  double get carbonFromDiet {
    double perMeal;
    switch (dietType) {
      case 'Low':
        perMeal = EmissionFactors.mealLow;
        break;
      case 'High':
        perMeal = EmissionFactors.mealHigh;
        break;
      default:
        perMeal = EmissionFactors.mealMedium;
    }
    return perMeal * meals;
  }

  double get totalCarbon => carbonFromTransport + carbonFromDiet;

  // ── Plastic ──────────────────────────────────────────────────────────────

  int get plasticGrams =>
      (bottlesUsed * EmissionFactors.bottleGrams) +
      (packagingUsed * EmissionFactors.packagingGrams) +
      (bagsUsed * EmissionFactors.bagGrams);

  int get plasticAvoided {
    int g = 0;
    if (plasticFreeGoals.contains('Refused plastic straw')) {
      g += EmissionFactors.strawAvoided;
    }
    if (plasticFreeGoals.contains('Used own reusable bag')) {
      g += EmissionFactors.reusableBagAvoided;
    }
    if (plasticFreeGoals.contains('Chose non-plastic option')) {
      g += EmissionFactors.nonPlasticAvoided;
    }
    return g;
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  Map<String, dynamic> toMap() => {
        'date': date,
        'transportMode': transportMode,
        'transportDistance': transportDistance,
        'dietType': dietType,
        'meals': meals,
        'completedHabits': completedHabits,
        'bottlesUsed': bottlesUsed,
        'packagingUsed': packagingUsed,
        'bagsUsed': bagsUsed,
        'plasticFreeGoals': plasticFreeGoals,
      };

  factory DailyLog.fromMap(Map<String, dynamic> m) => DailyLog(
        date: m['date'] as String,
        transportMode: m['transportMode'] as String,
        transportDistance: (m['transportDistance'] as num).toDouble(),
        dietType: m['dietType'] as String,
        meals: m['meals'] as int,
        completedHabits: List<String>.from(m['completedHabits'] as List),
        bottlesUsed: m['bottlesUsed'] as int,
        packagingUsed: m['packagingUsed'] as int,
        bagsUsed: m['bagsUsed'] as int,
        plasticFreeGoals: List<String>.from(m['plasticFreeGoals'] as List),
      );

  DailyLog copyWith({
    String? transportMode,
    double? transportDistance,
    String? dietType,
    int? meals,
    List<String>? completedHabits,
    int? bottlesUsed,
    int? packagingUsed,
    int? bagsUsed,
    List<String>? plasticFreeGoals,
  }) =>
      DailyLog(
        date: date,
        transportMode: transportMode ?? this.transportMode,
        transportDistance: transportDistance ?? this.transportDistance,
        dietType: dietType ?? this.dietType,
        meals: meals ?? this.meals,
        completedHabits: completedHabits ?? List.from(this.completedHabits),
        bottlesUsed: bottlesUsed ?? this.bottlesUsed,
        packagingUsed: packagingUsed ?? this.packagingUsed,
        bagsUsed: bagsUsed ?? this.bagsUsed,
        plasticFreeGoals: plasticFreeGoals ?? List.from(this.plasticFreeGoals),
      );
}

// ─────────────────────────────────────────────────────────────────────────────

class EnergyData {
  double electricityKwh; // monthly kWh
  double gasKwh;         // monthly kWh

  EnergyData({this.electricityKwh = 0, this.gasKwh = 0});

  double get monthlyCarbon =>
      (electricityKwh * EmissionFactors.electricity) +
      (gasKwh * EmissionFactors.gas);

  double get carbonPerDay => monthlyCarbon / 30.0;

  Map<String, dynamic> toMap() => {
        'electricityKwh': electricityKwh,
        'gasKwh': gasKwh,
      };

  factory EnergyData.fromMap(Map<String, dynamic> m) => EnergyData(
        electricityKwh: (m['electricityKwh'] as num).toDouble(),
        gasKwh: (m['gasKwh'] as num).toDouble(),
      );
}

// ─────────────────────────────────────────────────────────────────────────────

class FlightData {
  String date;
  bool isRoundTrip;
  double durationHours;

  FlightData({
    required this.date,
    this.isRoundTrip = true,
    this.durationHours = 1,
  });

  double get carbonKg {
    final base = durationHours * EmissionFactors.flightPerHour;
    return isRoundTrip ? base * 2 : base;
  }

  Map<String, dynamic> toMap() => {
        'date': date,
        'isRoundTrip': isRoundTrip,
        'durationHours': durationHours,
      };

  factory FlightData.fromMap(Map<String, dynamic> m) => FlightData(
        date: m['date'] as String,
        isRoundTrip: m['isRoundTrip'] as bool,
        durationHours: (m['durationHours'] as num).toDouble(),
      );
}

// ─────────────────────────────────────────────────────────────────────────────

class Achievement {
  final String id;
  final String title;
  final String description;
  final String emoji;
  bool earned;
  String? earnedDate;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    this.earned = false,
    this.earnedDate,
  });
}
