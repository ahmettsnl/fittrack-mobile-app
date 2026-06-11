import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  int currentPage = 0;

  final List<Map<String, dynamic>> pages = [
    {
      "image": "assets/onboarding/home.png",
      "icon": Icons.home,
      "title": "Home Dashboard",
      "desc":
      "See your daily burn target, workout plan and activity progress from the main screen.",
    },
    {
      "image": "assets/onboarding/diary.png",
      "icon": Icons.restaurant,
      "title": "Smart Diary",
      "desc":
      "Track meals, calories, protein, fat, carbs, water intake and daily weight.",
    },
    {
      "image": "assets/onboarding/routine.png",
      "icon": Icons.list,
      "title": "Create Routines",
      "desc":
      "Create your own workout routine by giving it a name, such as shoulder, chest or daily routine.",
    },
    {
      "image": "assets/onboarding/routine2.png",
      "icon": Icons.folder_open,
      "title": "Manage Your Routines",
      "desc":
      "After creating a routine, open it from the list and manage your workout plan easily.",
    },
    {
      "image": "assets/onboarding/routine3.png",
      "icon": Icons.fitness_center,
      "title": "Add Exercises",
      "desc":
      "Inside each routine, select exercises, set the number of sets and reps, then save your plan.",
    },
    {
      "image": "assets/onboarding/progress.png",
      "icon": Icons.show_chart,
      "title": "Track Progress",
      "desc":
      "Follow your weight goal, daily activity records and progress toward your fitness target.",
    },
  ];

  Future<void> finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("hasSeenOnboarding", true);

    if (!mounted) return;

    Navigator.pushReplacementNamed(context, "/home");
  }

  void nextPage() {
    if (currentPage < pages.length - 1) {
      setState(() {
        currentPage++;
      });
    } else {
      finishOnboarding();
    }
  }

  void previousPage() {
    if (currentPage > 0) {
      setState(() {
        currentPage--;
      });
    }
  }

  Widget buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(pages.length, (index) {
        final bool active = index == currentPage;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.white.withOpacity(0.45),
            borderRadius: BorderRadius.circular(20),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = pages[currentPage];

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              page["image"],
              fit: BoxFit.cover,
            ),
          ),

          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.55),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: finishOnboarding,
                      child: const Text(
                        "Skip",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),

                  const Spacer(),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.25),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 42,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primary
                              .withOpacity(0.15),
                          child: Icon(
                            page["icon"],
                            size: 44,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),

                        const SizedBox(height: 18),

                        Text(
                          page["title"],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          page["desc"],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.4,
                            color: Colors.grey[800],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  buildDots(),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      if (currentPage > 0)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: previousPage,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white),
                            ),
                            child: const Text("Back"),
                          ),
                        ),

                      if (currentPage > 0)
                        const SizedBox(width: 12),

                      Expanded(
                        child: ElevatedButton(
                          onPressed: nextPage,
                          child: Text(
                            currentPage == pages.length - 1
                                ? "Start Your Journey"
                                : "Next",
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}