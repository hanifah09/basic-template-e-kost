import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'theme/colors.dart';
import 'models/bill.dart';
import 'models/complaint.dart';
import 'services/api_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/history_screen.dart';
import 'screens/complaint_screen.dart';
import 'screens/landlord_dashboard_screen.dart';

void main() {
  // Initialize date formatting for Indonesia
  initializeDateFormatting('id_ID', null).then((_) {
    runApp(const EKostApp());
  });
}

class EKostApp extends StatelessWidget {
  const EKostApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-Kost Payment',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.background,
        primaryColor: AppColors.primary,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          secondary: AppColors.accent,
          background: AppColors.background,
          surface: AppColors.cardBg,
        ),
        textTheme: GoogleFonts.interTextTheme(
          ThemeData.light().textTheme,
        ),
        useMaterial3: true,
      ),
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({Key? key}) : super(key: key);

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  String? _currentRole; // null = Login, 'tenant' = Penyewa, 'landlord' = Pemilik
  bool _isLoading = true;

  List<Bill> _bills = [];
  List<Complaint> _complaints = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final billsData = await ApiService.getBills();
      final complaintsData = await ApiService.getComplaints();

      setState(() {
        _bills = billsData;
        _complaints = complaintsData;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('[API ERROR] Failed to fetch data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _onBillPaid(Bill paidBill) async {
    setState(() {
      _isLoading = true;
    });

    final success = await ApiService.payBill(paidBill.id);
    if (success) {
      // Reload from server to get accurate server formatting/dates
      await _fetchData();
    } else {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal melakukan pembayaran ke server.')),
        );
      }
    }
  }

  Future<void> _onAddComplaint(Complaint newComplaint) async {
    setState(() {
      _isLoading = true;
    });

    final added = await ApiService.addComplaint(
      title: newComplaint.title,
      description: newComplaint.description,
      category: newComplaint.category,
      priority: newComplaint.priority.name,
    );

    if (added != null) {
      await _fetchData();
    } else {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengirimkan laporan kendala.')),
        );
      }
    }
  }

  Future<void> _onUpdateComplaintStatus(String id, ComplaintStatus status) async {
    setState(() {
      _isLoading = true;
    });

    final success = await ApiService.updateComplaintStatus(id, status.name);
    if (success) {
      await _fetchData();
    } else {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memperbarui status laporan.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_currentRole == null) {
      return LoginScreen(
        onLoginSuccess: (role) {
          setState(() {
            _currentRole = role;
          });
          _fetchData(); // Reload data on login to ensure fresh credentials data
        },
      );
    }

    if (_currentRole == 'landlord') {
      return LandlordDashboardScreen(
        bills: _bills,
        complaints: _complaints,
        onUpdateComplaintStatus: _onUpdateComplaintStatus,
        onLogout: () {
          setState(() {
            _currentRole = null;
          });
        },
      );
    }

    // Otherwise, Penyewa (Tenant)
    return MainNavigationScaffold(
      bills: _bills,
      complaints: _complaints,
      onBillPaid: _onBillPaid,
      onAddComplaint: _onAddComplaint,
      onLogout: () {
        setState(() {
          _currentRole = null;
        });
      },
    );
  }
}

class MainNavigationScaffold extends StatefulWidget {
  final List<Bill> bills;
  final List<Complaint> complaints;
  final Function(Bill) onBillPaid;
  final Function(Complaint) onAddComplaint;
  final VoidCallback onLogout;

  const MainNavigationScaffold({
    Key? key,
    required this.bills,
    required this.complaints,
    required this.onBillPaid,
    required this.onAddComplaint,
    required this.onLogout,
  }) : super(key: key);

  @override
  State<MainNavigationScaffold> createState() => _MainNavigationScaffoldState();
}

class _MainNavigationScaffoldState extends State<MainNavigationScaffold> {
  int _currentIndex = 0;

  void _navigateToTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeScreen(
        bills: widget.bills,
        onBillPaid: widget.onBillPaid,
        onNavigateToHistory: () => _navigateToTab(1),
        onNavigateToComplaint: () => _navigateToTab(2),
        onLogout: widget.onLogout,
      ),
      HistoryScreen(bills: widget.bills),
      ComplaintScreen(
        complaints: widget.complaints,
        onAddComplaint: widget.onAddComplaint,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: screens[_currentIndex],
      bottomNavigationBar: _buildFloatingBottomBar(),
    );
  }

  Widget _buildFloatingBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Container(
            height: 66,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.black.withOpacity(0.04)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.05),
                  blurRadius: 15,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, FontAwesomeIcons.house, 'Beranda'),
                _buildNavItem(1, FontAwesomeIcons.receipt, 'Riwayat'),
                _buildNavItem(2, FontAwesomeIcons.screwdriverWrench, 'Kendala'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    bool isSelected = _currentIndex == index;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _navigateToTab(index),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FaIcon(
                icon,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                size: 18,
              ),
              if (isSelected) ...[
                const SizedBox(width: 8),
                Text(
                  label,
                  style: GoogleFonts.outfit(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
