import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:jobtracker_app/services/api_service.dart';
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDark = false;

  void toggleTheme() {
    setState(() {
      isDark = !isDark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: ResumeScreen(toggleTheme: toggleTheme, isDark: isDark),
    );
  }
}

class ResumeScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDark;

  const ResumeScreen({
    super.key,
    required this.toggleTheme,
    required this.isDark,
  });

  @override
  State<ResumeScreen> createState() => _ResumeScreenState();
}

class _ResumeScreenState extends State<ResumeScreen>
    with SingleTickerProviderStateMixin {
  Map<String, dynamic>? data;
  String message = "Upload your resume";
  bool isLoading = false;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(_controller);

    _slideAnimation = Tween<double>(begin: 50, end: 0).animate(_controller);

    _controller.forward();
  }

  Future<void> pickAndUpload() async {
    FilePickerResult? resultFile = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );

    if (resultFile == null) return;

    var file = resultFile.files.single;

    setState(() {
      isLoading = true;
      data = null;
    });

    try {
      String response;

      if (file.bytes != null) {
        response = await ApiService.uploadResumeWeb(file.bytes!, file.name);
      } else {
        response = await ApiService.uploadResume(file.path!);
      }

      var decoded = jsonDecode(response);

      setState(() {
        data = decoded;
        isLoading = false;
      });

      _controller.forward(from: 0);
    } catch (e) {
      setState(() {
        message = "Error: $e";
        isLoading = false;
      });
    }
  }

  Widget buildChips(List items, Color color) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map<Widget>((item) {
        return Chip(
          label: Text(
            item.toString(),
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: color,
        );
      }).toList(),
    );
  }

  Widget buildScore(int score) {
    return TweenAnimationBuilder(
      duration: const Duration(seconds: 1),
      tween: Tween<double>(begin: 0, end: score / 100),
      builder: (context, value, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 120,
              height: 120,
              child: CircularProgressIndicator(value: value, strokeWidth: 10),
            ),
            Text(
              "${(value * 100).toInt()}%",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ],
        );
      },
    );
  }

  Widget buildLoading() {
    return Column(
      children: [
        const SizedBox(height: 40),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(seconds: 2),
          builder: (context, value, child) {
            return Transform.rotate(
              angle: value * 6.3,
              child: Transform.scale(
                scale: 0.8 + (value * 0.4),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Colors.blue, Colors.purple],
                    ),
                  ),
                  child: const Icon(
                    Icons.analytics,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        const Text(
          "Analyzing resume...",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;

    return Scaffold(
      extendBodyBehindAppBar: true, // 🔥 important
      appBar: AppBar(
        backgroundColor: Colors.transparent, // 🔥 remove white
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Resume Analyzer",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.toggleTheme,
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? const LinearGradient(colors: [Colors.black, Colors.grey])
              : const LinearGradient(colors: [Colors.blue, Colors.purple]),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 80, 20, 20), // 🔥 spacing fix
          child: Column(
            children: [
              ElevatedButton(
                onPressed: isLoading ? null : pickAndUpload,
                child: const Text("Upload Resume"),
              ),
              const SizedBox(height: 20),
              if (isLoading)
                buildLoading()
              else if (data == null)
                Text(message, style: const TextStyle(color: Colors.white))
              else
                Expanded(
                  child: SingleChildScrollView(
                    child: Card(
                      elevation: 10,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Match Score",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 15),
                            Center(child: buildScore(data!['match_score'])),
                            const SizedBox(height: 25),
                            const Text(
                              "Matched Skills",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 10),
                            buildChips(data!['match_skills'], Colors.green),
                            const SizedBox(height: 20),
                            const Text(
                              "Missing Skills",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 10),
                            buildChips(data!['missing_skills'], Colors.red),
                            const SizedBox(height: 20),
                            const Text(
                              "Suggestions",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 10),
                            Text(data!['suggestions']),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
