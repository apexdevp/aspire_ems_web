// lib/features/admission/data/models/admission_models.dart
//
// Mirrors AdmissionPaymentResponseDto, AdmissionPaymentSummaryDto,
// AdmissionPaymentItemDto, and StudentResponseDto from the .NET API.

import 'package:equatable/equatable.dart';

// ─── Payment receipt ───────────────────────────────────────────────────
class PaymentReceipt extends Equatable {
  final int       receiptId;
  final String    publicId;
  final String    receiptNo;
  final int       applicationId;
  final DateTime  paymentDate;
  final double    amountPaid;
  final String    paymentMode;
  final String?   gatewayTxnId;
  final bool      isAdmissionFee;
  final String    status;

  const PaymentReceipt({
    required this.receiptId,
    required this.publicId,
    required this.receiptNo,
    required this.applicationId,
    required this.paymentDate,
    required this.amountPaid,
    required this.paymentMode,
    this.gatewayTxnId,
    this.isAdmissionFee = true,
    this.status = 'ACTIVE',
  });

  factory PaymentReceipt.fromJson(Map<String, dynamic> j) => PaymentReceipt(
        receiptId:      j['receiptId'] as int,
        publicId:       j['publicId']?.toString() ?? '',
        receiptNo:      j['receiptNo']?.toString() ?? '',
        applicationId:  j['applicationId'] as int? ?? 0,
        paymentDate:    DateTime.parse(j['paymentDate'].toString()),
        amountPaid:     (j['amountPaid'] as num).toDouble(),
        paymentMode:    j['paymentMode']?.toString() ?? 'CASH',
        gatewayTxnId:   j['gatewayTxnId']?.toString(),
        isAdmissionFee: j['isAdmissionFee'] as bool? ?? true,
        status:         j['status']?.toString() ?? 'ACTIVE',
      );

  @override List<Object?> get props => [receiptId];
}

// ─── Payment summary ───────────────────────────────────────────────────
class PaymentSummary {
  final int       applicationId;
  final double    totalDue;
  final double    totalPaid;
  final double    balance;
  final String    status;        // PAID | PARTIAL | PENDING
  final List<PaymentItem> receipts;

  const PaymentSummary({
    required this.applicationId,
    required this.totalDue,
    required this.totalPaid,
    required this.balance,
    required this.status,
    this.receipts = const [],
  });

  factory PaymentSummary.fromJson(Map<String, dynamic> j) => PaymentSummary(
        applicationId: j['applicationId'] as int? ?? 0,
        totalDue:      (j['totalDue']  as num?)?.toDouble() ?? 0,
        totalPaid:     (j['totalPaid'] as num?)?.toDouble() ?? 0,
        balance:       (j['balance']   as num?)?.toDouble() ?? 0,
        status:        j['status']?.toString() ?? 'PENDING',
        receipts:      (j['receipts'] as List? ?? [])
                        .map((e) => PaymentItem.fromJson(Map<String, dynamic>.from(e as Map)))
                        .toList(),
      );
}

class PaymentItem extends Equatable {
  final int       receiptId;
  final String    receiptNo;
  final DateTime  paymentDate;
  final double    amountPaid;
  final String    paymentMode;
  final String?   gatewayTxnId;
  final bool      cancelled;

  const PaymentItem({
    required this.receiptId,
    required this.receiptNo,
    required this.paymentDate,
    required this.amountPaid,
    required this.paymentMode,
    this.gatewayTxnId,
    this.cancelled = false,
  });

  factory PaymentItem.fromJson(Map<String, dynamic> j) => PaymentItem(
        receiptId:    j['receiptId'] as int,
        receiptNo:    j['receiptNo']?.toString() ?? '',
        paymentDate:  DateTime.parse(j['paymentDate'].toString()),
        amountPaid:   (j['amountPaid'] as num).toDouble(),
        paymentMode:  j['paymentMode']?.toString() ?? 'CASH',
        gatewayTxnId: j['gatewayTxnId']?.toString(),
        cancelled:    j['cancelled'] as bool? ?? false,
      );

  @override List<Object?> get props => [receiptId];
}

// ─── Student ───────────────────────────────────────────────────────────
class StudentModel extends Equatable {
  final int       id;
  final String    enrollmentNo;
  final String?   rollNo;
  final DateTime  admissionDate;
  final int       applicationId;
  final String?   applicationNo;
  final String?   courseName;
  final String?   academicYearName;
  final String    studentName;
  final String    mobile;
  final String?   email;
  final String?   gender;
  final DateTime? dob;
  final String    studentStatus;

  const StudentModel({
    required this.id,
    required this.enrollmentNo,
    this.rollNo,
    required this.admissionDate,
    required this.applicationId,
    this.applicationNo,
    this.courseName,
    this.academicYearName,
    required this.studentName,
    required this.mobile,
    this.email,
    this.gender,
    this.dob,
    this.studentStatus = 'ACTIVE',
  });

  factory StudentModel.fromJson(Map<String, dynamic> j) => StudentModel(
        id:               j['id'] as int,
        enrollmentNo:     j['enrollmentNo']?.toString() ?? '',
        rollNo:           j['rollNo']?.toString(),
        admissionDate:    DateTime.parse(j['admissionDate'].toString()),
        applicationId:    j['applicationId'] as int? ?? 0,
        applicationNo:    j['applicationNo']?.toString(),
        courseName:       j['courseName']?.toString(),
        academicYearName: j['academicYearName']?.toString(),
        studentName:      j['studentName']?.toString() ?? '',
        mobile:           j['mobile']?.toString() ?? '',
        email:            j['email']?.toString(),
        gender:           j['gender']?.toString(),
        dob:              j['dob'] != null ? DateTime.tryParse(j['dob'].toString()) : null,
        studentStatus:    j['studentStatus']?.toString() ?? 'ACTIVE',
      );

  @override List<Object?> get props => [id, enrollmentNo];
}

// ─── Payment request ───────────────────────────────────────────────────
class CreatePaymentRequest {
  final double  amount;
  final String  paymentMode;   // CASH | CARD | UPI | NETBANKING | CHEQUE | DD | ONLINE
  final String? gatewayTxnId;
  final String? gatewayName;
  final String? chequeNo;
  final String? bankName;
  final String? remarks;

  const CreatePaymentRequest({
    required this.amount,
    required this.paymentMode,
    this.gatewayTxnId,
    this.gatewayName,
    this.chequeNo,
    this.bankName,
    this.remarks,
  });

  Map<String, dynamic> toJson() => {
        'amount':       amount,
        'paymentMode':  paymentMode,
        'gatewayTxnId': gatewayTxnId,
        'gatewayName':  gatewayName,
        'chequeNo':     chequeNo,
        'bankName':     bankName,
        'remarks':      remarks,
      };
}
