import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://localhost:3000/api';

  // Employee endpoints
  static Future<List<dynamic>> getEmployees() async {
    final response = await http.get(Uri.parse('$baseUrl/employees'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['data'];
    }
    throw Exception('Failed to load employees');
  }

  static Future<Map<String, dynamic>> addEmployee(
      String name, String email, String role) async {
    final response = await http.post(
      Uri.parse('$baseUrl/employees'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'name': name, 'email': email, 'role': role}),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    throw Exception('Failed to add employee');
  }

  static Future<void> updateEmployee(
      int id, String name, String email, String role) async {
    final response = await http.put(
      Uri.parse('$baseUrl/employees/$id'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'name': name, 'email': email, 'role': role}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update employee');
    }
  }

  static Future<void> deleteEmployee(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/employees/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete employee');
    }
  }

  // Review endpoints
  static Future<List<dynamic>> getReviews() async {
    final response = await http.get(Uri.parse('$baseUrl/reviews'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['data'];
    }
    throw Exception('Failed to load reviews');
  }

  static Future<Map<String, dynamic>> getReviewById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/reviews/$id'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['data'];
    }
    throw Exception('Failed to load review');
  }

  static Future<Map<String, dynamic>> addReview(
      int employeeId, String title, String period, String status) async {
    final response = await http.post(
      Uri.parse('$baseUrl/reviews'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'employee_id': employeeId,
        'title': title,
        'period': period,
        'status': status,
      }),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    throw Exception('Failed to add review');
  }

  static Future<void> assignReviewer(int reviewId, int reviewerId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/reviews/$reviewId/assign'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'reviewer_id': reviewerId}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to assign reviewer');
    }
  }

  // Assignment endpoints
  static Future<List<dynamic>> getAssignmentsForReviewer(int reviewerId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/assignments/reviewer/$reviewerId'),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['data'];
    }
    throw Exception('Failed to load assignments');
  }

  // Feedback endpoints
  static Future<Map<String, dynamic>> submitFeedback(
      int reviewId, int assignmentId, String content, int rating) async {
    final response = await http.post(
      Uri.parse('$baseUrl/reviews/$reviewId/feedback'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'assignment_id': assignmentId,
        'content': content,
        'rating': rating,
      }),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    throw Exception('Failed to submit feedback');
  }

  static Future<List<dynamic>> getFeedbackForReview(int reviewId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/reviews/$reviewId/feedback'),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['data'];
    }
    throw Exception('Failed to load feedback');
  }
}