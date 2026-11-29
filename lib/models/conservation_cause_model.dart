import 'package:flutter/material.dart';

class ConservationCauseModel {
  final String id;
  final String locationId;
  final String title;
  final String subtitle;
  final String locationName;
  final String icon;
  final Color themeColor;
  final int targetAmountLkr;
  final int raisedAmountLkr;
  final int donorCount;
  final String urgencyNote;

  const ConservationCauseModel({
    required this.id,
    required this.locationId,
    required this.title,
    required this.subtitle,
    required this.locationName,
    required this.icon,
    required this.themeColor,
    required this.targetAmountLkr,
    required this.raisedAmountLkr,
    required this.donorCount,
    required this.urgencyNote,
  });

  double get progress => targetAmountLkr > 0
      ? (raisedAmountLkr / targetAmountLkr).clamp(0.0, 1.0)
      : 0.0;
}

class ConservationDonationModel {
  final String id;
  final String causeId;
  final String causeTitle;
  final String locationName;
  final String userId;
  final String donorName;
  final String schoolOrNote;
  final int amountLkr;
  final String paymentMethod;
  final DateTime timestamp;
  final String receiptCode;

  const ConservationDonationModel({
    required this.id,
    required this.causeId,
    required this.causeTitle,
    required this.locationName,
    required this.userId,
    required this.donorName,
    required this.schoolOrNote,
    required this.amountLkr,
    required this.paymentMethod,
    required this.timestamp,
    required this.receiptCode,
  });

  factory ConservationDonationModel.fromMap(
    Map<String, dynamic> map,
    String id,
  ) {
    return ConservationDonationModel(
      id: id,
      causeId: map['causeId'] as String? ?? '',
      causeTitle: map['causeTitle'] as String? ?? 'Ancient Heritage Fund',
      locationName: map['locationName'] as String? ?? 'Sri Lanka',
      userId: map['userId'] as String? ?? '',
      donorName: map['donorName'] as String? ?? 'Student Patron',
      schoolOrNote: map['schoolOrNote'] as String? ?? '',
      amountLkr: (map['amountLkr'] as num?)?.toInt() ?? 0,
      paymentMethod: map['paymentMethod'] as String? ?? '',
      timestamp: map['timestamp'] != null
          ? DateTime.tryParse(map['timestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
      receiptCode: map['receiptCode'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'causeId': causeId,
      'causeTitle': causeTitle,
      'locationName': locationName,
      'userId': userId,
      'donorName': donorName,
      'schoolOrNote': schoolOrNote,
      'amountLkr': amountLkr,
      'paymentMethod': paymentMethod,
      'timestamp': timestamp.toIso8601String(),
      'receiptCode': receiptCode,
    };
  }
}
