/// ----------------- MODEL -----------------
class Payment {
  final String schoolName;
  final String studentName;
  final String nis;
  final String className;
  final String paymentDate;
  final List<PaymentDetail> details;
  final double total;

  Payment({
    required this.schoolName,
    required this.studentName,
    required this.nis,
    required this.className,
    required this.paymentDate,
    required this.details,
    required this.total,
  });
}

class PaymentDetail {
  final String description;
  final double amount;

  PaymentDetail({required this.description, required this.amount});
}
