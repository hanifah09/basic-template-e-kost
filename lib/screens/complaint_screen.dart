import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/colors.dart';
import '../models/complaint.dart';

class ComplaintScreen extends StatefulWidget {
  final List<Complaint> complaints;
  final Function(Complaint) onAddComplaint;

  const ComplaintScreen({
    Key? key,
    required this.complaints,
    required this.onAddComplaint,
  }) : super(key: key);

  @override
  State<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends State<ComplaintScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  String selectedCategory = 'Air Conditioner';
  ComplaintPriority selectedPriority = ComplaintPriority.medium;

  final List<String> _categories = [
    'Air Conditioner',
    'Kamar Mandi',
    'Listrik / Lampu',
    'Wi-Fi & Internet',
    'Fasilitas Umum',
    'Lainnya',
  ];

  // Shared complaints state is retrieved from widget.complaints

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Laporan Kendala',
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold),
          unselectedLabelStyle: GoogleFonts.inter(),
          tabs: const [
            Tab(text: 'Buat Laporan'),
            Tab(text: 'Status Laporan'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        physics: const BouncingScrollPhysics(),
        children: [
          _buildFormTab(),
          _buildStatusTab(),
        ],
      ),
    );
  }

  Widget _buildFormTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category Selector
            Text(
              'Kategori Kendala',
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            _buildCategorySelector(),
            const SizedBox(height: 20),

            // Judul Laporan
            Text(
              'Judul Laporan',
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _titleController,
              style: GoogleFonts.inter(color: AppColors.textPrimary),
              decoration: _buildInputDecoration('Contoh: Wastafel Bocor, AC Tidak Dingin'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Judul laporan tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Deskripsi Detail
            Text(
              'Deskripsi Detail',
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _descController,
              style: GoogleFonts.inter(color: AppColors.textPrimary),
              maxLines: 4,
              decoration: _buildInputDecoration('Tulis detail lokasi dan deskripsi kerusakan...'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Deskripsi kerusakan tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Priority Selector
            Text(
              'Prioritas',
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            _buildPrioritySelector(),
            const SizedBox(height: 35),

            // Submit Button
            Container(
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: _submitComplaint,
                  child: Center(
                    child: Text(
                      'Kirim Laporan',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedCategory,
          dropdownColor: AppColors.cardBg,
          icon: const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
          isExpanded: true,
          style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 14),
          onChanged: (String? newValue) {
            if (newValue != null) {
              setState(() {
                selectedCategory = newValue;
              });
            }
          },
          items: _categories.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildPrioritySelector() {
    return Row(
      children: [
        _buildPriorityBtn(ComplaintPriority.low, 'Rendah', AppColors.success),
        const SizedBox(width: 10),
        _buildPriorityBtn(ComplaintPriority.medium, 'Sedang', AppColors.warning),
        const SizedBox(width: 10),
        _buildPriorityBtn(ComplaintPriority.high, 'Tinggi', AppColors.error),
      ],
    );
  }

  Widget _buildPriorityBtn(ComplaintPriority priority, String label, Color color) {
    bool isSelected = selectedPriority == priority;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            selectedPriority = priority;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.1) : AppColors.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : Colors.black.withOpacity(0.04),
              width: 1.5,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isSelected ? color : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusTab() {
    if (widget.complaints.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              FontAwesomeIcons.circleCheck,
              size: 60,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak ada laporan kendala',
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Kamar kos Anda dalam kondisi baik!',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      itemCount: widget.complaints.length,
      separatorBuilder: (context, index) => const SizedBox(height: 15),
      itemBuilder: (context, index) {
        final complaint = widget.complaints[widget.complaints.length - 1 - index]; // Show newest first
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.black.withOpacity(0.03)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.01),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      complaint.category,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  _buildStatusPill(complaint.status),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                complaint.title,
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                complaint.description,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              const Divider(color: Colors.black12, height: 1),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 12, color: AppColors.textMuted),
                      const SizedBox(width: 6),
                      Text(
                        complaint.date,
                        style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(Icons.flag, size: 12, color: AppColors.textMuted),
                      const SizedBox(width: 6),
                      Text(
                        'Prioritas: ${_getPriorityText(complaint.priority)}',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: _getPriorityColor(complaint.priority),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusPill(ComplaintStatus status) {
    Color color;
    String text;

    switch (status) {
      case ComplaintStatus.pending:
        color = AppColors.textMuted;
        text = 'Menunggu';
        break;
      case ComplaintStatus.inProgress:
        color = AppColors.warning;
        text = 'Diproses';
        break;
      case ComplaintStatus.solved:
        color = AppColors.success;
        text = 'Selesai';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  String _getPriorityText(ComplaintPriority priority) {
    switch (priority) {
      case ComplaintPriority.low:
        return 'Rendah';
      case ComplaintPriority.medium:
        return 'Sedang';
      case ComplaintPriority.high:
        return 'Tinggi';
    }
  }

  Color _getPriorityColor(ComplaintPriority priority) {
    switch (priority) {
      case ComplaintPriority.low:
        return AppColors.success;
      case ComplaintPriority.medium:
        return AppColors.warning;
      case ComplaintPriority.high:
        return AppColors.error;
    }
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(color: AppColors.textMuted, fontSize: 13),
      filled: true,
      fillColor: AppColors.cardBgSecondary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  void _submitComplaint() {
    if (_formKey.currentState!.validate()) {
      final newComplaint = Complaint(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text,
        description: _descController.text,
        category: selectedCategory,
        date: 'Hari ini',
        status: ComplaintStatus.pending,
        priority: selectedPriority,
      );

      widget.onAddComplaint(newComplaint);
      setState(() {
        _titleController.clear();
        _descController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Laporan kendala berhasil dikirim!',
            style: GoogleFonts.inter(),
          ),
          backgroundColor: AppColors.success,
        ),
      );

      // Switch to Status tab
      _tabController.animateTo(1);
    }
  }
}
