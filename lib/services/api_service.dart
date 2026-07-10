import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/bill.dart';
import '../models/complaint.dart';

class ApiService {
  // Use http://10.0.2.2:3000 for Android Emulators, http://localhost:3000 for Web and Desktop
  static String get baseUrl {
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  // Active status flag to fall back to mock data if backend server is not running
  static bool isOfflineMode = false;

  // Local mock database mirrors (used only when isOfflineMode = true)
  static final List<Bill> _mockBills = [
    Bill(
      id: '102',
      month: 'Juni 2026',
      dueDate: '10 Jun 2026',
      rentAmount: 1500000,
      electricityFee: 120000,
      waterFee: 30000,
      serviceFee: 50000,
      status: BillStatus.pending,
    ),
    Bill(
      id: '101',
      month: 'Mei 2026',
      dueDate: '10 Mei 2026',
      rentAmount: 1500000,
      electricityFee: 95000,
      waterFee: 30000,
      serviceFee: 50000,
      status: BillStatus.paid,
      paidDate: '05 Mei 2026, 09:14',
    ),
    Bill(
      id: '100',
      month: 'April 2026',
      dueDate: '10 Apr 2026',
      rentAmount: 1500000,
      electricityFee: 110000,
      waterFee: 30000,
      serviceFee: 50000,
      status: BillStatus.paid,
      paidDate: '07 Apr 2026, 14:32',
    ),
  ];

  static final List<Complaint> _mockComplaints = [
    Complaint(
      id: '1',
      title: 'AC Tidak Dingin',
      description: 'AC di kamar 204 mengeluarkan udara panas sejak kemarin sore. Remote AC berfungsi normal.',
      category: 'Air Conditioner',
      date: '24 Jun 2026',
      status: ComplaintStatus.inProgress,
      priority: ComplaintPriority.high,
    ),
    Complaint(
      id: '2',
      title: 'Gagang Pintu Kamar Mandi Longgar',
      description: 'Gagang pintu kamar mandi luar dekat dapur longgar dan hampir lepas.',
      category: 'Fasilitas Umum',
      date: '20 Jun 2026',
      status: ComplaintStatus.solved,
      priority: ComplaintPriority.low,
    ),
  ];

  // Utility to test connection to server and toggle mode
  static Future<void> checkServerConnection() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/bills')).timeout(const Duration(seconds: 2));
      if (response.statusCode == 200) {
        isOfflineMode = false;
        debugPrint('[API SERVICE] Connected to REST API successfully.');
      } else {
        isOfflineMode = true;
        debugPrint('[API SERVICE] Server returned status ${response.statusCode}. Using Offline Mock Mode.');
      }
    } catch (e) {
      isOfflineMode = true;
      debugPrint('[API SERVICE] Backend server unreachable (${e.toString()}). Using Offline Mock Mode.');
    }
  }

  // 1. Authenticate user
  static Future<Map<String, dynamic>> login(String email, String password, String role) async {
    await checkServerConnection();

    if (isOfflineMode) {
      // Simulate validation locally
      bool isLandlord = email.contains('pemilik') || role == 'landlord';
      return {
        'success': true,
        'role': isLandlord ? 'landlord' : 'tenant',
        'name': isLandlord ? 'Ibu Maria' : 'Rian'
      };
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password, 'role': role}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Login gagal: ${response.body}');
      }
    } catch (e) {
      debugPrint('[API ERROR] Login exception: $e');
      throw Exception('Gagal menghubungi server backend.');
    }
  }

  // 2. Fetch all bills
  static Future<List<Bill>> getBills() async {
    await checkServerConnection();

    if (isOfflineMode) {
      return List.from(_mockBills);
    }

    try {
      final response = await http.get(Uri.parse('$baseUrl/bills'));
      if (response.statusCode == 200) {
        List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((data) => _parseBill(data)).toList();
      } else {
        throw Exception('Failed to load bills');
      }
    } catch (e) {
      debugPrint('[API ERROR] getBills failed: $e. Falling back to mock.');
      return List.from(_mockBills);
    }
  }

  // 3. Mark a bill as paid
  static Future<bool> payBill(String id) async {
    await checkServerConnection();

    if (isOfflineMode) {
      final index = _mockBills.indexWhere((b) => b.id == id);
      if (index != -1) {
        final existing = _mockBills[index];
        final now = DateTime.now();
        final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
        final dateStr = '${now.day.toString().padLeft(2, '0')} ${months[now.month - 1]} ${now.year}, ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
        
        _mockBills[index] = Bill(
          id: existing.id,
          month: existing.month,
          dueDate: existing.dueDate,
          rentAmount: existing.rentAmount,
          electricityFee: existing.electricityFee,
          waterFee: existing.waterFee,
          serviceFee: existing.serviceFee,
          status: BillStatus.paid,
          paidDate: dateStr,
        );
        return true;
      }
      return false;
    }

    try {
      final response = await http.post(Uri.parse('$baseUrl/bills/$id/pay'));
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('[API ERROR] payBill failed: $e');
      return false;
    }
  }

  // 4. Fetch all complaints
  static Future<List<Complaint>> getComplaints() async {
    await checkServerConnection();

    if (isOfflineMode) {
      return List.from(_mockComplaints);
    }

    try {
      final response = await http.get(Uri.parse('$baseUrl/complaints'));
      if (response.statusCode == 200) {
        List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((data) => _parseComplaint(data)).toList();
      } else {
        throw Exception('Failed to load complaints');
      }
    } catch (e) {
      debugPrint('[API ERROR] getComplaints failed: $e. Falling back to mock.');
      return List.from(_mockComplaints);
    }
  }

  // 5. Submit a complaint
  static Future<Complaint?> addComplaint({
    required String title,
    required String description,
    required String category,
    required String priority,
  }) async {
    await checkServerConnection();

    if (isOfflineMode) {
      final newComp = Complaint(
        id: String.fromCharCodes(Iterable.generate(8, (_) => 48 + (DateTime.now().millisecond % 10))),
        title: title,
        description: description,
        category: category,
        date: 'Hari ini',
        status: ComplaintStatus.pending,
        priority: _parsePriorityStr(priority),
      );
      _mockComplaints.add(newComp);
      return newComp;
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/complaints'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'title': title,
          'description': description,
          'category': category,
          'priority': priority,
        }),
      );

      if (response.statusCode == 201) {
        final resJson = jsonDecode(response.body);
        return _parseComplaint(resJson['complaint']);
      }
      return null;
    } catch (e) {
      debugPrint('[API ERROR] addComplaint failed: $e');
      return null;
    }
  }

  // 6. Update complaint status
  static Future<bool> updateComplaintStatus(String id, String status) async {
    await checkServerConnection();

    if (isOfflineMode) {
      final index = _mockComplaints.indexWhere((c) => c.id == id);
      if (index != -1) {
        final existing = _mockComplaints[index];
        _mockComplaints[index] = Complaint(
          id: existing.id,
          title: existing.title,
          description: existing.description,
          category: existing.category,
          date: existing.date,
          status: _parseStatusStr(status),
          priority: existing.priority,
        );
        return true;
      }
      return false;
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/complaints/$id/status'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'status': status}),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('[API ERROR] updateComplaintStatus failed: $e');
      return false;
    }
  }

  // Parsers

  static Bill _parseBill(Map<String, dynamic> data) {
    return Bill(
      id: data['id'],
      month: data['month'],
      dueDate: data['dueDate'],
      rentAmount: (data['rentAmount'] as num).toDouble(),
      electricityFee: (data['electricityFee'] as num).toDouble(),
      waterFee: (data['waterFee'] as num).toDouble(),
      serviceFee: (data['serviceFee'] as num).toDouble(),
      status: data['status'] == 'paid' ? BillStatus.paid : BillStatus.pending,
      paidDate: data['paidDate'],
    );
  }

  static Complaint _parseComplaint(Map<String, dynamic> data) {
    return Complaint(
      id: data['id'],
      title: data['title'],
      description: data['description'],
      category: data['category'],
      date: data['date'],
      status: _parseStatusStr(data['status']),
      priority: _parsePriorityStr(data['priority']),
    );
  }

  static ComplaintStatus _parseStatusStr(String status) {
    switch (status) {
      case 'inProgress':
        return ComplaintStatus.inProgress;
      case 'solved':
        return ComplaintStatus.solved;
      default:
        return ComplaintStatus.pending;
    }
  }

  static ComplaintPriority _parsePriorityStr(String priority) {
    switch (priority) {
      case 'high':
        return ComplaintPriority.high;
      case 'low':
        return ComplaintPriority.low;
      default:
        return ComplaintPriority.medium;
    }
  }
}
