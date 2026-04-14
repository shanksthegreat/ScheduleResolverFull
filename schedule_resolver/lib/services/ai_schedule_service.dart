import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/schedule_analysis.dart';
import '../models/task_model.dart';

class AiScheduleService extends ChangeNotifier {
  ScheduleAnalysis? _currentAnalysis;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  // FIX: Points to private variable to avoid infinite loop
  ScheduleAnalysis? get currentAnalysis => _currentAnalysis;

  // IMPORTANT: Move your API key to a secure location later
  final String _apiKey = 'AIzaSyCqVggLWyqh6pkhPCe50CZSxQvQsKfWBak';

  Future<void> analyzeSchedule(List<TaskModel> tasks) async {
    if (_apiKey.isEmpty || tasks.isEmpty) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Use gemini-1.5-flash for stability
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _apiKey);
      final tasksJson = jsonEncode(tasks.map((t) => t.toJson()).toList());

      final prompt = """
        You are an expert student scheduling assistant. 
        The user has provided the following tasks in JSON format: $tasksJson
    
        Please provide exactly 4 sections using these exact headers:
        ### Detected Conflicts
        ### Ranked Tasks
        ### Recommended Schedule
        ### Explanation
      """;

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      if (response.text != null) {
        _currentAnalysis = _parseResponse(response.text!);
      } else {
        _errorMessage = "AI returned an empty response.";
      }
    } catch (e) {
      _errorMessage = 'Failed to analyze: $e';
      debugPrint(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  ScheduleAnalysis _parseResponse(String fullText) {
    String conflicts = "None detected";
    String rankedTasks = "";
    String recommendedSchedule = "";
    String explanation = "";

    // Split by the markdown header
    final sections = fullText.split('### ');

    for (var section in sections) {
      final trimmedSection = section.trim();

      if (trimmedSection.startsWith('Detected Conflicts')) {
        conflicts = trimmedSection.replaceFirst('Detected Conflicts', '').trim();
      } else if (trimmedSection.startsWith('Ranked Tasks')) {
        rankedTasks = trimmedSection.replaceFirst('Ranked Tasks', '').trim();
      } else if (trimmedSection.startsWith('Recommended Schedule')) {
        recommendedSchedule = trimmedSection.replaceFirst('Recommended Schedule', '').trim();
      } else if (trimmedSection.startsWith('Explanation')) {
        explanation = trimmedSection.replaceFirst('Explanation', '').trim();
      }
    }

    return ScheduleAnalysis(
      conflicts: conflicts,
      rankedTasks: rankedTasks,
      recommendedSchedule: recommendedSchedule,
      explanation: explanation,
    );
  }
}