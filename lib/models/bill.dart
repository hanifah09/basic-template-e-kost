enum BillStatus { pending, paid }

class Bill {
  final String id;
  final String month;
  final String dueDate;
  final double rentAmount;
  final double electricityFee;
  final double waterFee;
  final double serviceFee;
  final BillStatus status;
  final String? paidDate;

  Bill({
    required this.id,
    required this.month,
    required this.dueDate,
    required this.rentAmount,
    required this.electricityFee,
    required this.waterFee,
    required this.serviceFee,
    required this.status,
    this.paidDate,
  });

  double get totalAmount => rentAmount + electricityFee + waterFee + serviceFee;
}
