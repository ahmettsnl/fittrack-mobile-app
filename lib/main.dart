import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'register_page.dart';
import 'package:sqflite/sqflite.dart';
import 'package:fl_chart/fl_chart.dart';
import 'login_page.dart';
import 'onboarding_page.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.system);
ValueNotifier<String> languageNotifier = ValueNotifier("English");

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  languageNotifier.value = prefs.getString("language") ?? "English";

  final savedTheme = prefs.getString("theme") ?? "system";

  if (savedTheme == "light") {
    themeNotifier.value = ThemeMode.light;
  } else if (savedTheme == "dark") {
    themeNotifier.value = ThemeMode.dark;
  } else {
    themeNotifier.value = ThemeMode.system;
  }

  await dotenv.load(fileName: ".env");

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isLoggedIn = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  Future<void> checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final logged = prefs.getBool("isLoggedIn") ?? false;

    setState(() {
      isLoggedIn = logged;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentTheme, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'My App',
          themeMode: currentTheme,
          theme: ThemeData(
            brightness: Brightness.light,
            primarySwatch: Colors.blue,
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
          ),
          home: isLoggedIn ? const MainScreen() : const LoginPage(),
          routes: {
            "/home": (context) => const MainScreen(),
            "/login": (context) => const LoginPage(),
            "/register": (context) => const RegisterPage(),
            "/onboarding": (context) => const OnboardingPage(),
          },
        );
      },
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;


  void onItemTapped(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Builder(
        builder: (context) {
          switch (selectedIndex) {
            case 0:
              return HomePage(
                key: UniqueKey(),
              );

            case 1:
              return DiaryPage(
                key: UniqueKey(),
              );

            case 2:
              return const ExercisesPage();

            case 3:
              return const RoutinesPage();

            case 4:
              return ProgressPage(
                key: UniqueKey(),
              );

            case 5:
              return const ProfilePage();

            default:
              return const HomePage();
          }
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: onItemTapped,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book),
            label: "Diary",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: "Exercises",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: "Routines",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart),
            label: "Progress",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  @override
  void initState() {
    super.initState();
    loadUser();
    loadToday();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    loadUser();
  }

  int foodCalories = 0;
  int burnedCalories = 0;
  int protein = 0;
  int fat = 0;
  int carbs = 0;
  int checkedCalories = 0;
  int checkedProtein = 0;
  int checkedFat = 0;
  int checkedCarbs = 0;
  int exerciseTime = 30;
  int intensityBonus = 0;
  double currentWeight = 70;
  double targetWeight = 65;
  double startWeight = 0;
  double waterGoal = 0;
  double waterDrank = 0;
  int days = 30;
  String username = "";
  String today = DateTime.now().toString().substring(0, 10);
  List<String> mealPlan = [];
  bool isWeeklyMeal = false;
  String allergies = "";
  String injuries = "";
  String selectedExercise = "Running";
  String getTodayText() {
    final now = DateTime.now();

    return "${now.day}/${now.month}/${now.year}";
  }
  int get caloriesToBurnToday {
    int baseBurnGoal = (dailyCalorieGoal * 0.30).toInt();

    int result = baseBurnGoal + foodCalories - burnedCalories;

    if (result < 0) return 0;

    return result;
  }
  int get totalBurnTarget {
    int baseBurnGoal = 500;
    return baseBurnGoal + foodCalories;
  }
  int get dailyCalorieGoal {
    double weightLoss = currentWeight - targetWeight;

    if (weightLoss <= 0 || days <= 0) {
      return 2000;
    }

    int goal = ((weightLoss * 7700) / days).toInt();

    if (goal < 1200) return 1200;
    if (goal > 2500) return 2500;

    return goal;
  }
  int get baseBurnGoal {
    return (dailyCalorieGoal * 0.30).toInt();
  }

  String generateWorkoutPlan() {
    String injury = injuries.toLowerCase();

    if (injury.contains("knee")) {
      return "Low Impact Plan:\nCycling + Swimming 🚴‍♂️";
    }

    if (injury.contains("back")) {
      return "Safe Plan:\nWalking + Stretching 🚶";
    }

    if (injury.contains("shoulder")) {
      return "Lower Body Focus:\nRunning + Legs 🏃";
    }

    double weightLoss = currentWeight - targetWeight;

    if (weightLoss <= 0) {
      return "Maintain your current routine 👍";
    }

    double dailyCalories = (weightLoss * 7700) / days;
    int minutesNeeded = (dailyCalories / 6).toInt() + intensityBonus;

    if (minutesNeeded > exerciseTime) {
      return " Goal needs adjustment ⚠️\nIncrease available time \nor extend your deadline.";
    }

    if (minutesNeeded < 20) {
      return "Light Workout:\nWalking + Stretching";
    } else if (minutesNeeded < 40) {
      return "Moderate:\nJogging + Bodyweight";
    } else if (minutesNeeded < 60) {
      return "Intense:\nRunning + Core + HIIT";
    } else {
      return "Very Intense:\nHIIT + Cardio + Strength";
    }
  }

  void extendGoalByOneDay() async {
    setState(() {
      days += 1;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("days", days);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Goal extended by 1 day."),
      ),
    );
  }

  void keepDeadlineIncreaseIntensity() {
    setState(() {
      intensityBonus += 10;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Workout intensity increased."),
      ),
    );
  }

  List<String> generateMealPlan() {
    List<String> meals = [];

    bool losingWeight = currentWeight > targetWeight;

    List<String> baseMeals = losingWeight
        ? [
      "Grilled Chicken + Salad",
      "Omelette + Vegetables",
      "Yogurt + Nuts",
      "Rice + Chicken",
    ]
        : [
      "Steak + Rice",
      "Pasta + Chicken",
      "Egg + Bread",
      "Chicken Wrap",
    ];

    baseMeals.removeWhere((meal) {
      return allergies.toLowerCase().contains("milk") && meal.contains("Yogurt") ||
          allergies.toLowerCase().contains("egg") && meal.contains("Egg") ||
          allergies.toLowerCase().contains("nut") && meal.contains("Nuts");
    });

    int count = isWeeklyMeal ? 7 : 1;

    for (int i = 0; i < count; i++) {
      meals.add(baseMeals[i % baseMeals.length]);
    }

    return meals;
  }

  List<String> generateWeeklyPlan() {
    List<String> plan = [];

    String injury = injuries.toLowerCase();

    for (int i = 0; i < 7; i++) {
      if (i == 2 || i == 5) {
        plan.add("Rest Day 🛌");
      } else {
        if (injury.contains("knee")) {
          plan.add("Low Impact: Cycling + Stretching 🚴");
        } else if (injury.contains("back")) {
          plan.add("Light Plan: Walking + Mobility 🚶");
        } else if (injury.contains("shoulder")) {
          plan.add("Lower Body: Walking + Legs 🦵");
        } else {
          double weightLoss = currentWeight - targetWeight;
          double dailyCalories = weightLoss <= 0 ? 300 : (weightLoss * 7700) / days;
          int minutesNeeded = (dailyCalories / 6).toInt() + intensityBonus;

          if (minutesNeeded < 20) {
            plan.add("Walk 20 min 🚶");
          } else if (minutesNeeded < 40) {
            plan.add("Jog + Bodyweight 30 min 🏃");
          } else if (minutesNeeded < 60) {
            plan.add("Run + Core 45 min 🔥");
          } else {
            plan.add("HIIT + Cardio 60 min 💪");
          }
        }
      }
    }

    return plan;
  }

  int getTodayWorkoutCalories() {
    String todayPlan = generateWeeklyPlan()[DateTime.now().weekday - 1];

    if (todayPlan.contains("Rest Day")) return 0;
    if (todayPlan.contains("Walk")) return 150;
    if (todayPlan.contains("Cycling")) return 250;
    if (todayPlan.contains("Jog")) return 300;
    if (todayPlan.contains("Run")) return 400;
    if (todayPlan.contains("HIIT")) return 500;
    if (todayPlan.contains("Mobility")) return 120;
    if (todayPlan.contains("Legs")) return 250;

    return 200;
  }

  void addTodaysWorkout() async {
    int calories = getTodayWorkoutCalories();

    if (calories == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Today is a rest day.")),
      );
      return;
    }

    setState(() {
      burnedCalories += calories;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("burnedCalories", burnedCalories);

    await saveToday();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Today's workout added: $calories kcal")),
    );
  }

  final List<String> daysList = [
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Sat",
    "Sun",
  ];

  final Map<String, int> exercisesMap = {
    "Running": 300,
    "Walking": 150,
    "Cycling": 250,
    "Gym": 200,
  };

  final Map<String, Map<String, int>> foodMap = {
    "chicken": {"calories": 250, "protein": 31, "fat": 4, "carbs": 0},
    "rice": {"calories": 200, "protein": 4, "fat": 1, "carbs": 45},
    "egg": {"calories": 80, "protein": 6, "fat": 5, "carbs": 1},
    "apple": {"calories": 100, "protein": 0, "fat": 0, "carbs": 25},
    "bread": {"calories": 150, "protein": 5, "fat": 2, "carbs": 28},
    "banana": {"calories": 120, "protein": 1, "fat": 0, "carbs": 31},
    "pizza": {"calories": 300, "protein": 12, "fat": 10, "carbs": 35},
    "burger": {"calories": 500, "protein": 25, "fat": 25, "carbs": 40},
  };

  int calculateGoalCalories() {
    double weightLoss = currentWeight - targetWeight;
    double totalCaloriesToLose = weightLoss * 7700;

    double dailyDeficit = totalCaloriesToLose / days;

    if (dailyDeficit > 1000) {
      dailyDeficit = 1000;
    }

    int maintenance = 2500;

    return (maintenance - dailyDeficit).toInt();
  }

  final TextEditingController foodController = TextEditingController();
  final TextEditingController exerciseController = TextEditingController();

  int get remainingCalories =>
      calculateGoalCalories() - foodCalories + burnedCalories;

  double getProgress() {
    double total = startWeight - targetWeight;
    double done = startWeight - currentWeight;

    if (total <= 0) return 0;

    double progress = (done / total) * 100;

    if (progress < 0) progress = 0;
    if (progress > 100) progress = 100;

    return progress;
  }

  Future<void> saveToday() async {
    final db = await DatabaseHelper.instance.database;

    await db.insert(
      "daily_stats",
      {
        "date": today,
        "food": foodCalories,
        "exercise": burnedCalories,
        "weight": currentWeight,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> loadToday() async {
    final db = await DatabaseHelper.instance.database;


    final result = await db.query(
      "daily_stats",
      where: "date = ?",
      whereArgs: [today],
    );

    currentWeight = (result[0]["weight"] as num?)?.toDouble() ?? currentWeight;

    if (result.isNotEmpty) {
      setState(() {
        foodCalories = result[0]["food"] as int;
        burnedCalories = result[0]["exercise"] as int;
      });
    }
  }

  void missWorkoutDay() {
    void extendGoalByOneDay() {
      setState(() {
        days += 1;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Goal extended by 1 day."),
        ),
      );
    }

    void keepDeadlineIncreaseIntensity() {
      setState(() {
        intensityBonus += 10;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Workout intensity increased."),
        ),
      );
    }
  }

  void checkFood() {
    String input = foodController.text.toLowerCase().trim();

    int c = 0;
    int p = 0;
    int f = 0;
    int carb = 0;

    foodMap.forEach((key, value) {
      if (input.contains(key)) {
        c += value["calories"] ?? 0;
        p += value["protein"] ?? 0;
        f += value["fat"] ?? 0;
        carb += value["carbs"] ?? 0;
      }
    });

    setState(() {
      checkedCalories = c;
      checkedProtein = p;
      checkedFat = f;
      checkedCarbs = carb;
    });
  }

  void addFood() async {
    if (checkedCalories == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please check food first")),
      );
      return;
    }

    setState(() {
      foodCalories += checkedCalories;
      protein += checkedProtein;
      fat += checkedFat;
      carbs += checkedCarbs;

      checkedCalories = 0;
      checkedProtein = 0;
      checkedFat = 0;
      checkedCarbs = 0;
    });

    await saveToday();

    foodController.clear();
  }

  void loadUser() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      username = prefs.getString("name") ?? "";
      currentWeight = prefs.getDouble("weight") ?? 70;
      targetWeight = prefs.getDouble("targetWeight") ?? 65;
      days = prefs.getInt("days") ?? 30;
      exerciseTime = prefs.getInt("exerciseTime") ?? 30;
      startWeight = prefs.getDouble("weight") ?? 70;
      waterGoal = currentWeight * 0.033;
      allergies = prefs.getString("allergies") ?? "";
      injuries = prefs.getString("injuries") ?? "";
      foodCalories = prefs.getInt("foodCalories") ?? 0;
      protein = prefs.getInt("protein") ?? 0;
      fat = prefs.getInt("fat") ?? 0;
      carbs = prefs.getInt("carbs") ?? 0;
      foodCalories = prefs.getInt("foodCalories") ?? 0;
      burnedCalories = prefs.getInt("burnedCalories") ?? 0;
    });
  }

  void addWater() {
    setState(() {
      waterDrank += 0.25;
    });
  }

  void addExercise() {
    final value = int.tryParse(exerciseController.text) ?? 0;

    setState(() {
      burnedCalories += value;
    });

    exerciseController.clear();
  }

  @override
  Widget build(BuildContext context) {

    int goalCalories = 0;

    try {
      goalCalories = calculateGoalCalories();
    } catch (e) {
      goalCalories = 2000;
    }

    final int burnTarget = baseBurnGoal + foodCalories;

    final double burnProgress = burnTarget == 0
        ? 0.0
        : (burnedCalories / burnTarget).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF121212)
          : const Color(0xFFFFF8F0),
        appBar: AppBar(title: const Text("FitTrack")),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Welcome, $username 👋",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      "Today: ${getTodayText()}",
                      style: const TextStyle(fontSize: 16),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      "Stay consistent and reach your goal.",
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                elevation: 6,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "🔥 Calories To Burn Today",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 18),

                      Center(
                        child: Column(
                          children: [
                            Text(
                              "$caloriesToBurnToday",
                              style: const TextStyle(
                                fontSize: 46,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              "kcal should be burned",
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              const Text("Base Burn"),
                              Text(
                                "$baseBurnGoal",
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              const Text("Food"),
                              Text(
                                "$foodCalories",
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              const Text("Burned"),
                              Text(
                                "$burnedCalories",
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      LinearProgressIndicator(
                        value: burnProgress,
                      ),

                      const SizedBox(height: 8),

                      Text(
                        "Burn progress: ${(burnProgress * 100).toStringAsFixed(1)}%",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                elevation: 6,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text(
                        "Your Workout Plan",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      const SizedBox(height: 15),

                      const SizedBox(height: 12),

                      Text(
                        "Today: ${generateWeeklyPlan()[DateTime.now().weekday - 1]}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        "Estimated Burn: ${getTodayWorkoutCalories()} kcal",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 10),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: addTodaysWorkout,
                          child: const Text("Add Today's Workout"),
                        ),
                      ),

                      const SizedBox(height: 15),

                      const SizedBox(height: 12),

                      ElevatedButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) {
                              final weeklyPlan = generateWeeklyPlan();

                              return AlertDialog(
                                title: const Text("Weekly Plan"),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(7, (i) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Text("${daysList[i]} → ${weeklyPlan[i]}"),
                                    );
                                  }),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: const Text("Close"),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        child: const Text("View Weekly Plan"),
                      ),

                      const SizedBox(height: 10),

                      Text("Available time: $exerciseTime min/day"),


                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: extendGoalByOneDay,
                          child: const Text("Extend Goal by 1 Day"),
                        ),
                      ),

                      const SizedBox(height: 8),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: keepDeadlineIncreaseIntensity,
                          child: const Text("Keep Deadline, Increase Intensity"),
                        ),
                      ),


                      const SizedBox(height: 10),

                      Column(
                        children: mealPlan.map((meal) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Text(meal),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                elevation: 5,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Exercise Tracker 🏃",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 14),

                      DropdownButtonFormField<String>(
                        value: selectedExercise,
                        decoration: const InputDecoration(
                          labelText: "Select exercise",
                          border: OutlineInputBorder(),
                        ),
                        items: exercisesMap.keys.map((e) {
                          return DropdownMenuItem(
                            value: e,
                            child: Text(e),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              selectedExercise = value;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "Burned Today: $burnedCalories kcal",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            setState(() {
                              burnedCalories += exercisesMap[selectedExercise] ?? 0;
                            });

                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setInt("burnedCalories", burnedCalories);

                            await saveToday();
                          },
                          child: const Text("Add Exercise"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
        ),
    );
  }
}

class DiaryPage extends StatefulWidget {
  const DiaryPage({super.key});

  @override
  State<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends State<DiaryPage> {
  int foodCalories = 0;
  int burnedCalories = 0;
  List<String> mealPlan = [];
  bool isWeeklyMeal = false;
  String lastFood = "";
  String allergies = "";

  int checkedCalories = 0;
  int checkedProtein = 0;
  int checkedFat = 0;
  int checkedCarbs = 0;

  int protein = 0;
  int fat = 0;
  int carbs = 0;

  double currentWeight = 70;
  double waterGoal = 3.0;
  double waterDrank = 0.0;
  double targetWeight = 65;
  int days = 30;

  int get dailyCalorieGoal {
    double weightLoss = currentWeight - targetWeight;

    if (weightLoss <= 0 || days <= 0) {
      return 2000;
    }

    int goal = ((weightLoss * 7700) / days).toInt();

    if (goal < 1200) return 1200;
    if (goal > 2500) return 2500;

    return goal;
  }

  final TextEditingController foodController = TextEditingController();
  final TextEditingController diaryWeightController = TextEditingController();

  final Map<String, Map<String, int>> foodMap = {
    "chicken": {"calories": 250, "protein": 31, "fat": 4, "carbs": 0},
    "rice": {"calories": 200, "protein": 4, "fat": 1, "carbs": 45},
    "egg": {"calories": 80, "protein": 6, "fat": 5, "carbs": 1},
    "apple": {"calories": 100, "protein": 0, "fat": 0, "carbs": 25},
    "bread": {"calories": 150, "protein": 5, "fat": 2, "carbs": 28},
    "banana": {"calories": 120, "protein": 1, "fat": 0, "carbs": 31},
    "pizza": {"calories": 300, "protein": 12, "fat": 10, "carbs": 35},
    "burger": {"calories": 500, "protein": 25, "fat": 25, "carbs": 40},
  };

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  void loadUser() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      allergies = prefs.getString("allergies") ?? "";
      currentWeight = prefs.getDouble("weight") ?? 70;
      waterGoal = currentWeight * 0.033;
      waterDrank = prefs.getDouble("waterDrank") ?? 0.0;
      targetWeight = prefs.getDouble("targetWeight") ?? 65;
      days = prefs.getInt("days") ?? 30;

      foodCalories = prefs.getInt("foodCalories") ?? 0;
      burnedCalories = prefs.getInt("burnedCalories") ?? 0;
      protein = prefs.getInt("protein") ?? 0;
      fat = prefs.getInt("fat") ?? 0;
      carbs = prefs.getInt("carbs") ?? 0;
    });
  }

  void checkFood() async {
    String input = foodController.text.toLowerCase().trim();

    if (input.isEmpty) return;

    final nutrition = await SpoonacularNutritionService.getNutrition(input);

    setState(() {
      lastFood = input;

      checkedCalories = nutrition["calories"]!.toInt();
      checkedProtein = nutrition["protein"]!.toInt();
      checkedFat = nutrition["fat"]!.toInt();
      checkedCarbs = nutrition["carbs"]!.toInt();
    });

    if (checkedCalories == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Food not found or API limit reached")),
      );
    }
  }

  void addFood() async {
    if (checkedCalories == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please check food first")),
      );
      return;
    }

    setState(() {
      foodCalories += checkedCalories;
      protein += checkedProtein;
      fat += checkedFat;
      carbs += checkedCarbs;
    });

    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt("foodCalories", foodCalories);
    await prefs.setInt("protein", protein);
    await prefs.setInt("fat", fat);
    await prefs.setInt("carbs", carbs);

    setState(() {
      checkedCalories = 0;
      checkedProtein = 0;
      checkedFat = 0;
      checkedCarbs = 0;
      lastFood = "";
    });

    foodController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Food added to daily intake")),
    );
  }

  Future<void> generateMealPlanFromApi(bool weekly) async {
    final meals = await SpoonacularMealPlanService.generateMealPlan(
      weekly: weekly,
      targetCalories: 1800,
      allergies: allergies,
    );

    final allergyWords = allergies
        .toLowerCase()
        .split(",")
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final filteredMeals = meals.where((meal) {
      final lowerMeal = meal.toLowerCase();

      for (var allergy in allergyWords) {
        if (lowerMeal.contains(allergy)) {
          return false;
        }

        if (allergy == "nuts" &&
            (lowerMeal.contains("peanut") ||
                lowerMeal.contains("almond") ||
                lowerMeal.contains("walnut") ||
                lowerMeal.contains("cashew") ||
                lowerMeal.contains("hazelnut"))) {
          return false;
        }

        if (allergy == "milk" &&
            (lowerMeal.contains("cheese") ||
                lowerMeal.contains("yogurt") ||
                lowerMeal.contains("cream"))) {
          return false;
        }
      }

      return true;
    }).toList();

    setState(() {
      isWeeklyMeal = weekly;
      mealPlan = filteredMeals;
    });

    if (filteredMeals.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No safe meal found for your allergies")),
      );
    }
  }

  void addWater() async {
    setState(() {
      waterDrank += 0.25;

      if (waterDrank > waterGoal) {
        waterDrank = waterGoal;
      }
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble("waterDrank", waterDrank);
  }

  int get remainingCalories {
    int goalCalories = dailyCalorieGoal;
    return goalCalories - foodCalories + burnedCalories;
  }

  Widget diaryCard({
    required Widget child,
    Color? color,
  }) {
    return Card(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      elevation: 5,
      margin: const EdgeInsets.only(bottom: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF121212)
          : const Color(0xFFF5FAFF),
      appBar: AppBar(
        title: const Text("Diary"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            diaryCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Calories Remaining",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      "$remainingCalories kcal",
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text("Goal: $dailyCalorieGoal kcal"),
                  Text("Food: $foodCalories kcal"),
                  Text("Exercise: $burnedCalories kcal"),
                ],
              ),
            ),

            diaryCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Health Snapshot 💪",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Water"),
                      Text(
                        "${waterDrank.toStringAsFixed(1)}L / ${waterGoal.toStringAsFixed(1)}L",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  LinearProgressIndicator(
                    value: waterGoal == 0 ? 0 : waterDrank / waterGoal,
                    minHeight: 8,
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: addWater,
                      child: const Text("+ 250ml Water"),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Current Weight"),
                      Text(
                        "${currentWeight.toStringAsFixed(1)} kg",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            diaryCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Today's Summary 📊",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Food Calories"),
                      Text("$foodCalories kcal"),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Protein"),
                      Text("$protein g"),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Fat"),
                      Text("$fat g"),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Carbs"),
                      Text("$carbs g"),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Water"),
                      Text("${waterDrank.toStringAsFixed(1)} L"),
                    ],
                  ),
                ],
              ),
            ),

            diaryCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Meal Planner 🍽️",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    "Generate a daily or weekly meal suggestion.",
                  ),

                  const SizedBox(height: 14),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        generateMealPlanFromApi(false);
                      },
                      child: const Text("Generate Daily Meal"),
                    ),
                  ),

                  const SizedBox(height: 8),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        generateMealPlanFromApi(true);
                      },
                      child: const Text("Generate Weekly Meal"),
                    ),
                  ),

                  if (mealPlan.isNotEmpty) ...[
                    const SizedBox(height: 14),

                    const Text(
                      "Suggested Plan",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 8),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(mealPlan.length, (index) {
                        String dayName = "";
                        String mealTitle = mealPlan[index];

                        if (mealTitle.contains("|")) {
                          final parts = mealTitle.split("|");
                          dayName = parts[0];
                          mealTitle = parts[1];
                        }

                        String mealType;
                        if (index % 3 == 0) {
                          mealType = "Breakfast 🥣";
                        } else if (index % 3 == 1) {
                          mealType = "Lunch 🍗";
                        } else {
                          mealType = "Dinner 🍽️";
                        }

                        bool showDayTitle = index % 3 == 0 && dayName.isNotEmpty;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (showDayTitle) ...[
                              const SizedBox(height: 12),
                              Text(
                                dayName[0] + dayName.substring(1).toLowerCase(),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                            ],

                            Card(
                              margin: const EdgeInsets.symmetric(vertical: 5),
                              child: ListTile(
                                title: Text(
                                  mealType,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(mealTitle),
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ],
                ],
              ),
            ),

            diaryCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Food Tracker 🍔",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: foodController,
                    decoration: const InputDecoration(
                      labelText: "Enter food name",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: checkFood,
                      child: const Text("Check Food"),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const SizedBox(height: 12),

                  if (lastFood.isNotEmpty) ...[
                    const Text(
                      "Last Checked Food 🍽️",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      lastFood,
                      style: const TextStyle(
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 12),
                  ],

                  const Text(
                    "Nutrition Info 🥗",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Calories"),
                      Text("$checkedCalories kcal"),
                    ],
                  ),

                  const SizedBox(height: 6),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Protein"),
                      Text("$checkedProtein g"),
                    ],
                  ),

                  const SizedBox(height: 6),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Fat"),
                      Text("$checkedFat g"),
                    ],
                  ),

                  const SizedBox(height: 6),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Carbs"),
                      Text("$checkedCarbs g"),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: addFood,
                      child: const Text("Add To Daily Intake"),
                    ),
                  ),
                ],
              ),
            ),

            diaryCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Weight Tracker ⚖️",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: diaryWeightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Today's weight",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final newWeight = double.tryParse(diaryWeightController.text);

                        if (newWeight == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Please enter a valid weight")),
                          );
                          return;
                        }

                        final prefs = await SharedPreferences.getInstance();

                        await prefs.setDouble("weight", newWeight);
                        print("SAVED WEIGHT: $newWeight");

                        setState(() {
                          currentWeight = newWeight;
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Weight saved")),
                        );
                      },
                      child: const Text("Save Weight"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ExercisesPage extends StatefulWidget {
  const ExercisesPage({super.key});

  @override
  State<ExercisesPage> createState() => _ExercisesPageState();
}

class _ExercisesPageState extends State<ExercisesPage> {
  late Future<List<dynamic>> exercises;
  List<dynamic> allExercises = [];
  List<dynamic> filteredExercises = [];
  Set<String> favoriteNames = {};

  void filterExercises(String query) {
    final results = allExercises.where((e) {
      final name = e['name']?.toString().toLowerCase() ?? "";
      return name.contains(query.toLowerCase());
    }).toList();

    setState(() {
      filteredExercises = results;
    });
  }

  @override
  void initState() {
    super.initState();
    exercises = ApiService.fetchExercises();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    final favs = await DatabaseHelper.instance.getFavorites();

    setState(() {
      favoriteNames = favs.map((e) => e['name'] as String).toSet();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Exercises"),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              onChanged: filterExercises,
              decoration: InputDecoration(
                hintText: "Search exercise...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: exercises,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          } else {
            final data = snapshot.data!;
            print("EXERCISE COUNT: ${data.length}");

            if (allExercises.length != data.length) {
              allExercises = data;
              filteredExercises = data;
            }

            void filterExercises(String query) {
              final results = allExercises.where((e) {
                final name = e['name']?.toString().toLowerCase() ?? "";
                return name.contains(query.toLowerCase());
              }).toList();

              setState(() {
                filteredExercises = results;
              });
            }

            return ListView.builder(
              itemCount: filteredExercises.length,
              itemBuilder: (context, index) {
                final e = filteredExercises[index];

                String name = e['name']?.toString() ?? "No name";
                String bodyPart = e['bodyPart']?.toString() ?? "Unknown";
                String target = e['target']?.toString() ?? "Unknown";
                String gif = e['gifUrl']?.toString() ?? "";

                return ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ExerciseDetailPage(exercise: e),
                      ),
                    );
                  },
                  title: Text(name),
                  subtitle: Text("$bodyPart • $target"),
                  leading: gif.isNotEmpty
                      ? Image.network(
                    gif,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                  )
                      : const Icon(Icons.fitness_center),

                );
              },
            );
          }
        },
      ),
    );
  }
}

class ExerciseEntry {
  final int? id;
  final int? routineId;
  final String exerciseName;
  final int sets;
  final int reps;

  ExerciseEntry({
    this.id,
    this.routineId,
    required this.exerciseName,
    required this.sets,
    required this.reps,
  });
}

class Routine {
  final int? id;
  final String routineName;
  final List<ExerciseEntry> exercises;

  Routine({
    this.id,
    required this.routineName,
    required this.exercises,
  });
}

class RoutinesPage extends StatefulWidget {
  const RoutinesPage({super.key});

  @override
  State<RoutinesPage> createState() => _RoutinesPageState();
}

class _RoutinesPageState extends State<RoutinesPage> {
  final TextEditingController routineController = TextEditingController();
  final TextEditingController exerciseController = TextEditingController();
  final TextEditingController setsController = TextEditingController();
  final TextEditingController repsController = TextEditingController();

  final dbHelper = DatabaseHelper.instance;
  final List<Routine> routines = [];

  @override
  void initState() {
    super.initState();
    loadRoutines();
  }

  Future<void> deleteRoutine(int routineId) async {
    await dbHelper.deleteRoutine(routineId);
    await loadRoutines();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Routine deleted")),
    );
  }

  Future<void> loadRoutines() async {
    final routineMaps = await dbHelper.getRoutines();

    List<Routine> loadedRoutines = [];

    for (var routineMap in routineMaps) {
      final int routineId = routineMap['id'] as int;
      final exerciseMaps = await dbHelper.getExercisesByRoutine(routineId);

      final exercises = exerciseMaps.map((e) {
        return ExerciseEntry(
          id: e['id'] as int,
          routineId: e['routine_id'] as int,
          exerciseName: e['exercise_name'] as String,
          sets: e['sets'] as int,
          reps: e['reps'] as int,
        );
      }).toList();

      loadedRoutines.add(
        Routine(
          id: routineId,
          routineName: routineMap['routine_name'] as String,
          exercises: exercises,
        ),
      );
    }

    setState(() {
      routines.clear();
      routines.addAll(loadedRoutines);
    });
  }

  Future<void> addRoutine() async {
    if (routineController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter routine name")),
      );
      return;
    }

    await DatabaseHelper.instance.insertRoutine(
      routineController.text.trim(),
    );

    routineController.clear();

    await loadRoutines();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Routine created")),
    );
  }

  Widget buildRoutineCard(Routine routine) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RoutineDetailPage(routine: routine),
          ),
        ).then((_) {
          loadRoutines();
        });
      },
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    routine.routineName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      if (routine.id != null) {
                        deleteRoutine(routine.id!);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...routine.exercises.map(
                    (e) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(e.exerciseName),
                  subtitle: Text("Sets: ${e.sets} | Reps: ${e.reps}"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    routineController.dispose();
    exerciseController.dispose();
    setsController.dispose();
    repsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    backgroundColor: Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF121212)
        : const Color(0xFFF0F0F8),
      appBar: AppBar(
        title: const Text("Routines"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: routineController,
              decoration: const InputDecoration(
                labelText: "Routine Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: addRoutine,
                child: const Text("Create Routine"),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: routines.isEmpty
                  ? const Center(child: Text("No routines yet"))
                  : ListView.builder(
                itemCount: routines.length,
                itemBuilder: (context, index) {
                  return buildRoutineCard(routines[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  List<Map<String, dynamic>> stats = [];

  double currentWeight = 70;
  double targetWeight = 65;
  int days = 30;

  int foodCalories = 0;
  int burnedCalories = 0;

  @override
  void initState() {
    super.initState();
    loadStats();
    loadUser();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    loadUser();
    loadStats();
  }

  Future<void> loadStats() async {
    final data = await DatabaseHelper.instance.getAllStats();

    setState(() {
      stats = data;
    });
  }

  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    print("PROGRESS WEIGHT: ${prefs.getDouble("weight")}");

    setState(() {
      currentWeight = prefs.getDouble("weight") ?? 70;
      targetWeight = prefs.getDouble("targetWeight") ?? 65;
      days = prefs.getInt("days") ?? 30;

      foodCalories = prefs.getInt("foodCalories") ?? 0;
      burnedCalories = prefs.getInt("burnedCalories") ?? 0;
    });
  }

  double getGoalProgress() {
    if (currentWeight <= targetWeight) return 1;

    double total = currentWeight - targetWeight;
    if (total <= 0) return 0;

    double progress = 1 - (total / currentWeight);

    if (progress < 0) return 0;
    if (progress > 1) return 1;

    return progress;
  }

  String getGoalMessage() {
    double progress = getGoalProgress() * 100;

    if (progress >= 80) {
      return "Excellent progress! Keep going 🎉";
    } else if (progress >= 50) {
      return "Good job! Stay consistent 💪";
    } else {
      return "Stay consistent with your plan.";
    }
  }

  Widget progressCard({required Widget child}) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      elevation: 5,
      margin: const EdgeInsets.only(bottom: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double needToLose = currentWeight - targetWeight;
    if (needToLose < 0) needToLose = 0;

    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF121212)
          : const Color(0xFFF6FFF6),
      appBar: AppBar(
        title: const Text("Progress"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              loadUser();
              loadStats();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            progressCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Progress Overview 📈",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 14),

                  Text("Current Weight: ${currentWeight.toStringAsFixed(1)} kg"),
                  Text("Target Weight: ${targetWeight.toStringAsFixed(1)} kg"),

                  const SizedBox(height: 14),

                  LinearProgressIndicator(
                    value: getGoalProgress(),
                    minHeight: 8,
                  ),

                  const SizedBox(height: 8),

                  Text(
                    "Goal Progress: ${(getGoalProgress() * 100).toStringAsFixed(1)}%",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            progressCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Goal Status 🎯",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text("Need to lose: ${needToLose.toStringAsFixed(1)} kg"),
                  Text("Target duration: $days days"),

                  const SizedBox(height: 8),

                  Text(
                    needToLose == 0
                        ? "You reached your target! 🎉"
                        : getGoalMessage(),
                  ),
                ],
              ),
            ),

            progressCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Weight Trend 📉",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Start: ${currentWeight.toStringAsFixed(1)} kg"),
                      Text("Target: ${targetWeight.toStringAsFixed(1)} kg"),
                    ],
                  ),

                  const SizedBox(height: 12),

                  LinearProgressIndicator(
                    value: getGoalProgress(),
                    minHeight: 10,
                  ),

                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Current"),
                      Text(
                        "${currentWeight.toStringAsFixed(1)} kg",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Text(
                    "Progress toward your target weight.",
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

      progressCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Daily Records 📊",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Text("Food: $foodCalories kcal"),
            Text("Exercise: $burnedCalories kcal"),

            const SizedBox(height: 8),

            Text(
              "Today's activity summary.",
              style: TextStyle(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
          ],
        ),
      ),
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String name = "";
  String email = "";
  int age = 0;
  double height = 0;
  double weight = 0;
  double targetWeight = 0;
  int days = 0;
  String country = "";
  String address = "";
  String allergies = "";
  String injuries = "";

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      name = prefs.getString("name") ?? "";
      email = prefs.getString("email") ?? "";
      age = prefs.getInt("age") ?? 0;
      height = prefs.getDouble("height") ?? 0;
      weight = prefs.getDouble("weight") ?? 0;
      targetWeight = prefs.getDouble("targetWeight") ?? 0;
      days = prefs.getInt("days") ?? 0;
      country = prefs.getString("country") ?? "";
      address = prefs.getString("address") ?? "";
      allergies = prefs.getString("allergies") ?? "";
      injuries = prefs.getString("injuries") ?? "";
    });
  }

  Widget menuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget page,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => page),
          );

          if (result == true) {
            loadUser();
          }
        },
      ),
    );
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("isLoggedIn", false);

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      "/login",
          (route) => false,
    );
  }

  Future<void> deleteAccount() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      "/register",
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF121212)
          : const Color(0xFFEFE9F4),
      appBar: AppBar(
        title: const Text("Profile & Settings"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 45,
              child: Icon(Icons.person, size: 50),
            ),
            const SizedBox(height: 10),

            Text(
              name.isEmpty ? "User Profile" : "Hello, $name 👋",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 25),

            menuCard(
              icon: Icons.person,
              title: "Personal Info",
              subtitle: "Name, email, age, height and location",
              page: PersonalInfoPage(
                name: name,
                email: email,
                age: age,
                height: height,
                country: country,
                address: address,
              ),
            ),

            menuCard(
              icon: Icons.flag,
              title: "Goal Info",
              subtitle: "Weight target and goal duration",
              page: GoalInfoPage(
                weight: weight,
                targetWeight: targetWeight,
                days: days,
              ),
            ),

            menuCard(
              icon: Icons.health_and_safety,
              title: "Health Info",
              subtitle: "Allergies and injuries",
              page: HealthInfoPage(
                allergies: allergies,
                injuries: injuries,
              ),
            ),

            menuCard(
              icon: Icons.settings,
              title: "Settings",
              subtitle: "Theme, language and password",
              page: const SettingsPage(),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: logout,
                child: const Text("Logout"),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: deleteAccount,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                child: const Text("Delete Account"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PersonalInfoPage extends StatefulWidget {
  final String name;
  final String email;
  final int age;
  final double height;
  final String country;
  final String address;

  const PersonalInfoPage({
    super.key,
    required this.name,
    required this.email,
    required this.age,
    required this.height,
    required this.country,
    required this.address,
  });

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController ageController;
  late TextEditingController heightController;
  late TextEditingController countryController;
  late TextEditingController addressController;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(text: widget.name);
    emailController = TextEditingController(text: widget.email);
    ageController = TextEditingController(text: widget.age.toString());
    heightController = TextEditingController(text: widget.height.toString());
    countryController = TextEditingController(text: widget.country);
    addressController = TextEditingController(text: widget.address);
  }

  Future<void> savePersonalInfo() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString("name", nameController.text);
    await prefs.setString("email", emailController.text);
    await prefs.setInt("age", int.tryParse(ageController.text) ?? widget.age);
    await prefs.setDouble(
      "height",
      double.tryParse(heightController.text) ?? widget.height,
    );
    await prefs.setString("country", countryController.text);
    await prefs.setString("address", addressController.text);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Personal info updated")),
    );

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Personal Info"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Age",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: heightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Height",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: countryController,
              decoration: const InputDecoration(
                labelText: "Country",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: addressController,
              decoration: const InputDecoration(
                labelText: "Address",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: savePersonalInfo,
                child: const Text("Save Personal Info"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GoalInfoPage extends StatefulWidget {
  final double weight;
  final double targetWeight;
  final int days;

  const GoalInfoPage({
    super.key,
    required this.weight,
    required this.targetWeight,
    required this.days,
  });

  @override
  State<GoalInfoPage> createState() => _GoalInfoPageState();
}

class _GoalInfoPageState extends State<GoalInfoPage> {
  late TextEditingController weightController;
  late TextEditingController targetWeightController;
  late TextEditingController daysController;

  @override
  void initState() {
    super.initState();

    weightController = TextEditingController(text: widget.weight.toString());
    targetWeightController =
        TextEditingController(text: widget.targetWeight.toString());
    daysController = TextEditingController(text: widget.days.toString());
  }

  Future<void> saveGoal() async {
    final prefs = await SharedPreferences.getInstance();

    final newWeight = double.tryParse(weightController.text);
    final newTargetWeight = double.tryParse(targetWeightController.text);
    final newDays = int.tryParse(daysController.text);

    if (newWeight == null || newTargetWeight == null || newDays == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter valid values")),
      );
      return;
    }

    await prefs.setDouble("weight", newWeight);
    await prefs.setDouble("targetWeight", newTargetWeight);
    await prefs.setInt("days", newDays);

    print("SAVED GOAL WEIGHT: $newWeight");
    print("SAVED TARGET WEIGHT: $newTargetWeight");
    print("SAVED DAYS: $newDays");

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Goal updated successfully")),
    );

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Goal Info"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: weightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Current Weight",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: targetWeightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Target Weight",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: daysController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Goal Duration Days",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            Text(
              "Need to lose: ${(double.tryParse(weightController.text) ?? widget.weight) - (double.tryParse(targetWeightController.text) ?? widget.targetWeight)} kg",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveGoal,
                child: const Text("Save Goal"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HealthInfoPage extends StatefulWidget {
  final String allergies;
  final String injuries;

  const HealthInfoPage({
    super.key,
    required this.allergies,
    required this.injuries,
  });

  @override
  State<HealthInfoPage> createState() => _HealthInfoPageState();
}

class _HealthInfoPageState extends State<HealthInfoPage> {
  late TextEditingController allergyController;
  late TextEditingController injuryController;

  @override
  void initState() {
    super.initState();

    allergyController = TextEditingController(text: widget.allergies);
    injuryController = TextEditingController(text: widget.injuries);
  }

  Future<void> saveHealthInfo() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString("allergies", allergyController.text);
    await prefs.setString("injuries", injuryController.text);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Health info updated")),
    );

    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    allergyController.dispose();
    injuryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Health Info"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "These values are used to personalize your meal and workout plans.",
              style: TextStyle(fontSize: 14),
            ),

            const SizedBox(height: 16),
            TextField(
              controller: allergyController,
              decoration: const InputDecoration(
                labelText: "Allergies",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: injuryController,
              decoration: const InputDecoration(
                labelText: "Injuries",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveHealthInfo,
                child: const Text("Save Health Info"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  Future<void> changePassword() async {
    final prefs = await SharedPreferences.getInstance();

    final savedPassword = prefs.getString("password") ?? "";

    if (oldPasswordController.text != savedPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Old password is incorrect")),
      );
      return;
    }

    if (newPasswordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter new password")),
      );
      return;
    }

    if (newPasswordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Passwords do not match")),
      );
      return;
    }

    await prefs.setString("password", newPasswordController.text);

    oldPasswordController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Password changed successfully")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text("Language"),
              subtitle: const Text("Choose app language"),
              trailing: DropdownButton<String>(
                value: languageNotifier.value,
                items: const [
                  DropdownMenuItem(
                    value: "English",
                    child: Text("English"),
                  ),
                  DropdownMenuItem(
                    value: "Turkish",
                    child: Text("Turkish"),
                  ),
                ],
                onChanged: (value) async {
                  if (value != null) {
                    languageNotifier.value = value;

                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setString("language", value);
                  }
                },
              ),
            ),

            ListTile(
              leading: const Icon(Icons.dark_mode),
              title: const Text("Theme"),
              subtitle: const Text("Choose app appearance"),
              trailing: DropdownButton<ThemeMode>(
                value: themeNotifier.value,
                items: const [
                  DropdownMenuItem(
                    value: ThemeMode.system,
                    child: Text("System"),
                  ),
                  DropdownMenuItem(
                    value: ThemeMode.light,
                    child: Text("Light"),
                  ),
                  DropdownMenuItem(
                    value: ThemeMode.dark,
                    child: Text("Dark"),
                  ),
                ],
                onChanged: (value) async {
                  if (value != null) {
                    themeNotifier.value = value;

                    final prefs = await SharedPreferences.getInstance();

                    if (value == ThemeMode.light) {
                      await prefs.setString("theme", "light");
                    } else if (value == ThemeMode.dark) {
                      await prefs.setString("theme", "dark");
                    } else {
                      await prefs.setString("theme", "system");
                    }
                  }
                },
              ),
            ),

            const SizedBox(height: 20),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Change Password",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: oldPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Old Password",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "New Password",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: confirmPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Confirm New Password",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: changePassword,
                child: const Text("Change Password"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RoutineDetailPage extends StatefulWidget {
  final Routine routine;

  const RoutineDetailPage({super.key, required this.routine});

  @override
  State<RoutineDetailPage> createState() => _RoutineDetailPageState();
}

class _RoutineDetailPageState extends State<RoutineDetailPage> {
  final TextEditingController exerciseController = TextEditingController();
  final TextEditingController setsController = TextEditingController();
  final TextEditingController repsController = TextEditingController();

  final dbHelper = DatabaseHelper.instance;
  late Routine routine;
  List<dynamic> apiExercises = [];
  String? selectedApiExercise;

  @override
  void initState() {
    super.initState();

    routine = widget.routine;

    loadExercises();
    loadApiExercises();
  }

  Future<void> loadExercises() async {
    if (routine.id == null) return;

    final exerciseMaps = await dbHelper.getExercisesByRoutine(routine.id!);

    final exercises = exerciseMaps.map((e) {
      return ExerciseEntry(
        id: e['id'] as int,
        routineId: e['routine_id'] as int,
        exerciseName: e['exercise_name'] as String,
        sets: e['sets'] as int,
        reps: e['reps'] as int,
      );
    }).toList();

    setState(() {
      routine = Routine(
        id: routine.id,
        routineName: routine.routineName,
        exercises: exercises,
      );
    });
  }

  Future<void> loadApiExercises() async {
    final data = await ApiService.fetchExercises();

    setState(() {
      apiExercises = data;
      if (apiExercises.isNotEmpty) {
        selectedApiExercise = apiExercises.first['name'];
      }
    });
  }

  Future<void> addExercise() async {
    final String name = exerciseController.text.trim();
    final int sets = int.tryParse(setsController.text.trim()) ?? 0;
    final int reps = int.tryParse(repsController.text.trim()) ?? 0;

    if (name.isEmpty || sets <= 0 || reps <= 0 || routine.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields correctly"),
        ),
      );

      Navigator.pop(context, true);
      return;
    }

    await dbHelper.insertExercise(
      routineId: routine.id!,
      exerciseName: name,
      sets: sets,
      reps: reps,
    );

    exerciseController.clear();
    setsController.clear();
    repsController.clear();

    await loadExercises();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Exercise saved")),
    );
  }

  Future<void> deleteExercise(int exerciseId) async {
    await dbHelper.deleteExercise(exerciseId);
    await loadExercises();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Exercise deleted")),
    );
  }

  @override
  void dispose() {
    exerciseController.dispose();
    setsController.dispose();
    repsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(routine.routineName),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: selectedApiExercise,
              decoration: const InputDecoration(
                labelText: "Select Exercise",
                border: OutlineInputBorder(),
              ),
              items: apiExercises.map((e) {
                final name = e['name']?.toString() ?? "Unknown";

                return DropdownMenuItem<String>(
                  value: name,
                  child: Text(name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedApiExercise = value;
                  exerciseController.text = value ?? "";
                });
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: setsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Sets",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: repsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Reps",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: addExercise,
                child: const Text("Add Exercise"),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: routine.exercises.isEmpty
                  ? const Center(child: Text("No exercises yet"))
                  : ListView.builder(
                itemCount: routine.exercises.length,
                itemBuilder: (context, index) {
                  final e = routine.exercises[index];
                  return ListTile(
                    title: Text(e.exerciseName),
                    subtitle: Text("Sets: ${e.sets} | Reps: ${e.reps}"),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        if (e.id != null) {
                          deleteExercise(e.id!);
                        }
                      },
                    ),

                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ExerciseDetailPage extends StatelessWidget {
  final dynamic exercise;

  const ExerciseDetailPage({super.key, required this.exercise});

  @override
  Widget build(BuildContext context) {
    String name = exercise['name'] ?? "No name";
    String bodyPart = exercise['bodyPart'] ?? "Unknown";
    String target = exercise['target'] ?? "Unknown";
    String equipment = exercise['equipment'] ?? "Unknown";
    String gif = exercise['gifUrl'] ?? "";
    print("DETAIL GIF URL: $gif");

    List secondaryMuscles = exercise['secondaryMuscles'] ?? [];
    List instructions = exercise['instructions'] ?? [];

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (gif.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  gif,
                  width: double.infinity,
                  height: 250,
                  fit: BoxFit.cover,
                ),
              ),

            const SizedBox(height: 20),

            Text(
              name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    infoRow("Body Part", bodyPart),
                    infoRow("Target Muscle", target),
                    infoRow("Equipment", equipment),
                    infoRow(
                      "Secondary Muscles",
                      secondaryMuscles.isEmpty
                          ? "None"
                          : secondaryMuscles.join(", "),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Instructions",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            if (instructions.isEmpty)
              const Text("No instructions available.")
            else
              Column(
                children: List.generate(instructions.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 13,
                          child: Text("${index + 1}"),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            instructions[index].toString(),
                            style: const TextStyle(fontSize: 15),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
          ],
        ),
      ),
    );
  }

  Widget infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(value),
          ),
        ],
      ),
    );
  }
}