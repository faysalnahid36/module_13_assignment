import 'package:flutter/material.dart';



class home extends StatefulWidget {
  const home({super.key});

  @override
  //State<home> createState() => _CalculatorAppState();
  State<home> createState() => _BMICalculatorAppState();
}

class _BMICalculatorAppState extends State<home> {
  bool isDark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.green,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: Colors.green,
        ),
      ),
      home: BMIScreen(
        isDark: isDark,
        onThemeToggle: () {
          setState(() => isDark = !isDark);
        },
      ),
    );
  }
}

class BMIScreen extends StatefulWidget {
  final bool isDark;
  final VoidCallback onThemeToggle;

  const BMIScreen({super.key, required this.isDark, required this.onThemeToggle});

  @override
  State<BMIScreen> createState() => _BMIScreenState();
}

class _BMIScreenState extends State<BMIScreen> {
  // Controllers
  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController feetController = TextEditingController();
  final TextEditingController inchController = TextEditingController();

  // Units
  String weightUnit = "kg";
  String heightUnit = "cm";

  double? bmi;
  String category = "";
  Color categoryColor = Colors.grey;

  double convertWeightToKg() {
    if (weightController.text.isEmpty) return 0;
    double value = double.parse(weightController.text);
    return weightUnit == "kg" ? value : value * 0.45359237;
  }

  double convertHeightToMeters() {
    if (heightUnit == "cm" && heightController.text.isNotEmpty) {
      return double.parse(heightController.text) / 100;
    } else if (heightUnit == "m" && heightController.text.isNotEmpty) {
      return double.parse(heightController.text);
    } else if (heightUnit == "ft") {
      double feet = double.tryParse(feetController.text) ?? 0;
      double inch = double.tryParse(inchController.text) ?? 0;

      if (inch >= 12) {
        feet += (inch ~/ 12);
        inch = inch % 12;
        feetController.text = feet.toString();
        inchController.text = inch.toString();
      }

      return (feet * 12 + inch) * 0.0254;
    }
    return 0;
  }

  void calculateBMI() {
    double weight = convertWeightToKg();
    double height = convertHeightToMeters();

    if (weight <= 0 || height <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter valid weight & height.")),
      );
      return;
    }

    setState(() {
      bmi = weight / (height * height);
      setCategory();
    });
  }

  void setCategory() {
    if (bmi == null) return;

    if (bmi! < 18.5) {
      category = "Underweight";
      categoryColor = Colors.blue;
    } else if (bmi! <= 24.9) {
      category = "Normal";
      categoryColor = Colors.green;
    } else if (bmi! <= 29.9) {
      category = "Overweight";
      categoryColor = Colors.orange;
    } else {
      category = "Obese";
      categoryColor = Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("BMI Calculator"),
        actions: [
          IconButton(
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onThemeToggle,
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            // Weight
            const Align(
              alignment: Alignment.centerLeft,
              child: Text("Weight", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: weightController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 20), // Bigger Text
                    decoration: const InputDecoration(
                      labelText: "Enter weight",
                      labelStyle: TextStyle(fontSize: 18),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                DropdownButton(
                  value: weightUnit,
                  style: TextStyle(
                    fontSize: 18,
                    color: widget.isDark ? Colors.white : Colors.black, // FIX
                  ),
                  dropdownColor: widget.isDark ? Colors.grey[900] : Colors.white,
                  iconEnabledColor: widget.isDark ? Colors.white : Colors.black,
                  items: const [
                    DropdownMenuItem(value: "kg", child: Text("KG")),
                    DropdownMenuItem(value: "lb", child: Text("LB")),
                  ],
                  onChanged: (value) => setState(() => weightUnit = value.toString()),
                ),

              ],
            ),

            const SizedBox(height: 25),

// Height
            const Align(
              alignment: Alignment.centerLeft,
              child: Text("Height", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            ),
            Row(
              children: [
                DropdownButton(
                  value: heightUnit,
                  style: TextStyle(
                    fontSize: 18,
                    color: widget.isDark ? Colors.white : Colors.black,
                  ),
                  dropdownColor: widget.isDark ? Colors.grey[900] : Colors.white,
                  iconEnabledColor: widget.isDark ? Colors.white : Colors.black,
                  items: const [
                    DropdownMenuItem(value: "cm", child: Text("CM")),
                    DropdownMenuItem(value: "m", child: Text("M")),
                    DropdownMenuItem(value: "ft", child: Text("FT + IN")),
                  ],
                  onChanged: (value) => setState(() => heightUnit = value.toString()),
                ),

                const SizedBox(width: 10),
                Expanded(
                  child: heightUnit == "ft"
                      ? Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: feetController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(fontSize: 20),
                          decoration: const InputDecoration(
                            labelText: "Feet",
                            labelStyle: TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: inchController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(fontSize: 20),
                          decoration: const InputDecoration(
                            labelText: "Inch",
                            labelStyle: TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                    ],
                  )
                      : TextField(
                    controller: heightController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 20),
                    decoration: InputDecoration(
                      labelText: "Enter height ($heightUnit)",
                      labelStyle: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),

              ],
            ),


            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: calculateBMI,
              child: const Text("CALCULATE BMI"),
            ),

            const SizedBox(height: 30),

            if (bmi != null)
              Center(
                child: SizedBox(
                  width: 300,
                  child: Card(
                    color: categoryColor.withOpacity(0.15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Text(
                            "Output (Result Card)",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            "BMI: ${bmi!.toStringAsFixed(1)}",
                            style:
                            const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          Chip(
                            label: Text(
                              category,
                              style: const TextStyle(color: Colors.white, fontSize: 18),
                            ),
                            backgroundColor: categoryColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
