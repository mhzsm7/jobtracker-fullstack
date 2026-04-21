import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:jobtracker_app/services/api_service.dart';
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ResumeScreen(),
    );
  }
}

class ResumeScreen extends StatefulWidget {
  const ResumeScreen({super.key});

  @override
  State<ResumeScreen> createState() => _ResumeScreenState();
}

class _ResumeScreenState extends State<ResumeScreen> {
  String result = "No result yet";

  Future<void> pickAndUpload() async {
    FilePickerResult? resultFile = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );

    if (resultFile == null) {
      setState(() {
        result = "No file selected";
      });
      return;
    }

    var file = resultFile.files.single;

    try {
      String response;

      if (file.bytes != null) {
        response = await ApiService.uploadResumeWeb(file.bytes!, file.name);
      } else {
        response = await ApiService.uploadResume(file.path!);
      }

      print("RAW RESPONSE: $response");

      // ✅ SAFE JSON PARSE (no crash)
      try {
        var data = jsonDecode(response);

        setState(() {
          result =
              """
Score: ${data['match_score'] ?? 'N/A'}

Skills: ${(data['match_skills'] ?? []).join(', ')}

Missing Skills: ${(data['missing_skills'] ?? []).join(', ')}

Suggestion: ${data['suggestions'] ?? 'N/A'}
""";
        });
      } catch (jsonError) {
        // 👇 If JSON fails, show raw response
        setState(() {
          result = "Server Response:\n$response";
        });
      }
    } catch (e) {
      setState(() {
        result = "Error: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Resume Analyzer"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: pickAndUpload,
              child: const Text("Upload Resume"),
            ),
            const SizedBox(height: 30),
            Expanded(
              child: SingleChildScrollView(
                child: Text(result, style: const TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
