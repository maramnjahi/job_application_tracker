import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

enum JobStatus { applied, interviewing, offer, accepted, rejected }

extension JobStatusX on JobStatus {
  String get label {
    switch (this) {
      case JobStatus.applied:
        return 'Applied';
      case JobStatus.interviewing:
        return 'Interviewing';
      case JobStatus.offer:
        return 'Offer';
      case JobStatus.accepted:
        return 'Accepted';
      case JobStatus.rejected:
        return 'Rejected';
    }
  }

  Color get color {
    switch (this) {
      case JobStatus.applied:
        return AppColors.statusApplied;
      case JobStatus.interviewing:
        return AppColors.statusInterviewing;
      case JobStatus.offer:
        return AppColors.statusOffer;
      case JobStatus.accepted:
        return AppColors.statusAccepted;
      case JobStatus.rejected:
        return AppColors.statusRejected;
    }
  }

  static JobStatus fromString(String value) => JobStatus.values.firstWhere(
        (status) => status.name == value,
        orElse: () => JobStatus.applied,
      );
}

class JobApplication {
  JobApplication({
    required this.id,
    required this.company,
    required this.position,
    required this.status,
    DateTime? createdAt,
    this.deadline,
    this.interviewDate,
    this.notes,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final String company;
  final String position;
  final JobStatus status;
  final DateTime createdAt;
  final DateTime? deadline;
  final DateTime? interviewDate;
  final String? notes;

  JobApplication copyWith({
    String? id,
    String? company,
    String? position,
    JobStatus? status,
    DateTime? createdAt,
    DateTime? deadline,
    DateTime? interviewDate,
    String? notes,
  }) {
    return JobApplication(
      id: id ?? this.id,
      company: company ?? this.company,
      position: position ?? this.position,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      deadline: deadline ?? this.deadline,
      interviewDate: interviewDate ?? this.interviewDate,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company': company,
      'position': position,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'deadline': deadline?.toIso8601String(),
      'interviewDate': interviewDate?.toIso8601String(),
      'notes': notes,
    };
  }

  factory JobApplication.fromJson(Map<String, dynamic> json) {
    return JobApplication(
      id: json['id'] as String,
      company: json['company'] as String,
      position: json['position'] as String,
      status: JobStatusX.fromString(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      deadline: _parseDate(json['deadline'] as String?),
      interviewDate: _parseDate(json['interviewDate'] as String?),
      notes: json['notes'] as String?,
    );
  }
}

DateTime? _parseDate(String? value) {
  if (value == null || value.isEmpty) return null;
  return DateTime.tryParse(value);
}
