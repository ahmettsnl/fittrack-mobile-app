import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  int currentStep = 0;

  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final heightController = TextEditingController();
  final weightController = TextEditingController();
  final targetWeightController = TextEditingController();
  final daysController = TextEditingController();
  final exerciseTimeController = TextEditingController();

  final countryController = TextEditingController();
  final addressController = TextEditingController();
  final allergyController = TextEditingController();
  final injuryController = TextEditingController();

  void nextStep() {
    if (currentStep == 0 && !validateAccountStep()) return;
    if (currentStep == 1 && !validateGoalStep()) return;

    if (currentStep < 2) {
      setState(() {
        currentStep++;
      });
    }
  }

  bool validateAccountStep() {
    final name = nameController.text.trim();
    final age = int.tryParse(ageController.text.trim());
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (name.isEmpty) {
      showError("Please enter your name");
      return false;
    }

    if (age == null || age < 12 || age > 100) {
      showError("Age must be between 12 and 100");
      return false;
    }

    if (!email.contains("@") || !email.contains(".")) {
      showError("Please enter a valid email");
      return false;
    }

    if (password.length < 6) {
      showError("Password must be at least 6 characters");
      return false;
    }

    if (password != confirmPassword) {
      showError("Passwords do not match");
      return false;
    }

    return true;
  }

  bool validateGoalStep() {
    final height = double.tryParse(heightController.text.trim());
    final weight = double.tryParse(weightController.text.trim());
    final targetWeight = double.tryParse(targetWeightController.text.trim());
    final days = int.tryParse(daysController.text.trim());
    final exerciseTime = int.tryParse(exerciseTimeController.text.trim());

    if (height == null || height < 100 || height > 230) {
      showError("Height must be between 100 and 230 cm");
      return false;
    }

    if (weight == null || weight < 30 || weight > 250) {
      showError("Weight must be between 30 and 250 kg");
      return false;
    }

    if (targetWeight == null || targetWeight < 30 || targetWeight > 250) {
      showError("Target weight must be between 30 and 250 kg");
      return false;
    }

    if (days == null || days < 7 || days > 365) {
      showError("Goal duration must be between 7 and 365 days");
      return false;
    }

    if (exerciseTime == null || exerciseTime < 5 || exerciseTime > 300) {
      showError("Exercise time must be between 5 and 300 minutes");
      return false;
    }

    return true;
  }

  void previousStep() {
    if (currentStep > 0) {
      setState(() {
        currentStep--;
      });
    }
  }

  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    final age = int.tryParse(ageController.text.trim());
    final height = double.tryParse(heightController.text.trim());
    final weight = double.tryParse(weightController.text.trim());
    final targetWeight = double.tryParse(targetWeightController.text.trim());
    final days = int.tryParse(daysController.text.trim());
    final exerciseTime = int.tryParse(exerciseTimeController.text.trim());

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty ||
        ageController.text.trim().isEmpty ||
        heightController.text.trim().isEmpty ||
        weightController.text.trim().isEmpty ||
        targetWeightController.text.trim().isEmpty ||
        daysController.text.trim().isEmpty ||
        exerciseTimeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    if (!email.contains("@") || !email.contains(".")) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid email")),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password must be at least 6 characters")),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Passwords do not match")),
      );
      return;
    }

    if (age == null || age < 12 || age > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Age must be between 12 and 100")),
      );
      return;
    }

    if (height == null || height < 100 || height > 230) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Height must be between 100 and 230 cm")),
      );
      return;
    }

    if (weight == null || weight < 30 || weight > 250) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Weight must be between 30 and 250 kg")),
      );
      return;
    }

    if (targetWeight == null || targetWeight < 30 || targetWeight > 250) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Target weight must be between 30 and 250 kg")),
      );
      return;
    }

    if (days == null || days < 7 || days > 365) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Goal duration must be between 7 and 365 days")),
      );
      return;
    }

    if (exerciseTime == null || exerciseTime < 5 || exerciseTime > 300) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Exercise time must be between 5 and 300 minutes")),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove("foodCalories");
    await prefs.remove("burnedCalories");
    await prefs.remove("protein");
    await prefs.remove("fat");
    await prefs.remove("carbs");
    await prefs.remove("waterDrank");
    await prefs.remove("lastFood");
    await prefs.remove("routine");

    await prefs.setString("name", name);
    await prefs.setInt("age", age);
    await prefs.setString("email", email);
    await prefs.setString("password", password);

    await prefs.setDouble("height", height);
    await prefs.setDouble("weight", weight);
    await prefs.setDouble("targetWeight", targetWeight);
    await prefs.setInt("days", days);
    await prefs.setInt("exerciseTime", exerciseTime);

    await prefs.setString("country", countryController.text.trim());
    await prefs.setString("address", addressController.text.trim());
    await prefs.setString("allergies", allergyController.text.trim());
    await prefs.setString("injuries", injuryController.text.trim());

    await prefs.setBool("isLoggedIn", true);

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, "/onboarding");
  }

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget buildAccountStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Account Info",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),

        TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: "Name",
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
          controller: emailController,
          decoration: const InputDecoration(
            labelText: "Email",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),

        TextField(
          controller: passwordController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: "Password",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),

        TextField(
          controller: confirmPasswordController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: "Confirm Password",
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget buildGoalStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Body & Goal",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),

        TextField(
          controller: heightController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "Height (cm)",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),

        TextField(
          controller: weightController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "Current Weight (kg)",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),

        TextField(
          controller: targetWeightController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "Target Weight (kg)",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),

        TextField(
          controller: daysController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "Goal Duration (days)",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),

        TextField(
          controller: exerciseTimeController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "Daily Exercise Minutes",
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget buildHealthStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Health Info",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),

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
        const SizedBox(height: 12),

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
      ],
    );
  }

  Widget getCurrentStep() {
    if (currentStep == 0) return buildAccountStep();
    if (currentStep == 1) return buildGoalStep();
    return buildHealthStep();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF121212)
          : const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text("Create Account"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (currentStep + 1) / 3,
            ),

            const SizedBox(height: 20),

            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: getCurrentStep(),
              ),
            ),

            const SizedBox(height: 30),

            Row(
              children: [
                if (currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: previousStep,
                      child: const Text("Back"),
                    ),
                  ),

                if (currentStep > 0) const SizedBox(width: 10),

                Expanded(
                  child: ElevatedButton(
                    onPressed: currentStep == 2 ? register : nextStep,
                    child: Text(currentStep == 2 ? "Register" : "Next"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}