// lib/features/teacher/data/models/teacher_dashboard_model.dart

import 'package:equatable/equatable.dart';

class TeacherDashboard extends Equatable {
  final TeacherSummary       teacher;
  final TeacherCounters      counters;
  final List<EnquirySnippet> openEnquiries;
  final List<AppSnippet>     pendingReviews;
  final List<FollowupSnippet> dueFollowups;

  const TeacherDashboard({
    required this.teacher,
    required this.counters,
    this.openEnquiries  = const [],
    this.pendingReviews = const [],
    this.dueFollowups   = const [],
  });

  factory TeacherDashboard.fromJson(Map<String, dynamic> j) => TeacherDashboard(
        teacher:       TeacherSummary.fromJson(Map<String,dynamic>.from(j['teacher'] as Map? ?? {})),
        counters:      TeacherCounters.fromJson(Map<String,dynamic>.from(j['counters'] as Map? ?? {})),
        openEnquiries: (j['openEnquiries'] as List? ?? [])
                          .map((e) => EnquirySnippet.fromJson(Map<String,dynamic>.from(e as Map)))
                          .toList(),
        pendingReviews: (j['pendingReviews'] as List? ?? [])
                          .map((e) => AppSnippet.fromJson(Map<String,dynamic>.from(e as Map)))
                          .toList(),
        dueFollowups:  (j['dueFollowups'] as List? ?? [])
                          .map((e) => FollowupSnippet.fromJson(Map<String,dynamic>.from(e as Map)))
                          .toList(),
      );

  @override List<Object?> get props => [teacher, counters, openEnquiries, pendingReviews, dueFollowups];
}

class TeacherSummary extends Equatable {
  final int     id;
  final String  fullName;
  final String? email;
  final String? mobile;
  final String  rolesCsv;

  const TeacherSummary({
    required this.id,
    required this.fullName,
    this.email,
    this.mobile,
    this.rolesCsv = '',
  });

  factory TeacherSummary.fromJson(Map<String, dynamic> j) => TeacherSummary(
        id:       j['id'] as int? ?? 0,
        fullName: j['fullName']?.toString() ?? '',
        email:    j['email']?.toString(),
        mobile:   j['mobile']?.toString(),
        rolesCsv: j['rolesCsv']?.toString() ?? '',
      );

  List<String> get roles =>
      rolesCsv.split(',').where((s) => s.trim().isNotEmpty).toList();

  @override List<Object?> get props => [id, fullName, rolesCsv];
}

class TeacherCounters extends Equatable {
  final int openEnquiries, followupsThisWeek, pendingApplications,
            approvedThisMonth, activeStudents;
  const TeacherCounters({
    this.openEnquiries       = 0,
    this.followupsThisWeek   = 0,
    this.pendingApplications = 0,
    this.approvedThisMonth   = 0,
    this.activeStudents      = 0,
  });
  factory TeacherCounters.fromJson(Map<String, dynamic> j) => TeacherCounters(
        openEnquiries:       j['openEnquiries']       as int? ?? 0,
        followupsThisWeek:   j['followupsThisWeek']   as int? ?? 0,
        pendingApplications: j['pendingApplications'] as int? ?? 0,
        approvedThisMonth:   j['approvedThisMonth']   as int? ?? 0,
        activeStudents:      j['activeStudents']      as int? ?? 0,
      );
  @override List<Object?> get props =>
      [openEnquiries, followupsThisWeek, pendingApplications, approvedThisMonth, activeStudents];
}

class EnquirySnippet extends Equatable {
  final int       id;
  final String    enquiryNo;
  final DateTime  enquiryDate;
  final String    studentName;
  final String    mobile;
  final String?   courseName;
  final String    enquiryStatus;
  final int       followupCount;
  final DateTime? lastFollowupAt;

  const EnquirySnippet({
    required this.id,
    required this.enquiryNo,
    required this.enquiryDate,
    required this.studentName,
    required this.mobile,
    this.courseName,
    this.enquiryStatus = 'OPEN',
    this.followupCount = 0,
    this.lastFollowupAt,
  });

  factory EnquirySnippet.fromJson(Map<String, dynamic> j) => EnquirySnippet(
        id:             j['id'] as int,
        enquiryNo:      j['enquiryNo']?.toString() ?? '',
        enquiryDate:    DateTime.parse(j['enquiryDate'].toString()),
        studentName:    j['studentName']?.toString() ?? '',
        mobile:         j['mobile']?.toString() ?? '',
        courseName:     j['courseName']?.toString(),
        enquiryStatus:  j['enquiryStatus']?.toString() ?? 'OPEN',
        followupCount:  j['followupCount'] as int? ?? 0,
        lastFollowupAt: j['lastFollowupAt'] != null
                          ? DateTime.tryParse(j['lastFollowupAt'].toString())
                          : null,
      );

  @override List<Object?> get props => [id];
}

class AppSnippet extends Equatable {
  final int       id;
  final String    applicationNo;
  final String    studentName;
  final String?   courseName;
  final String    applicationStatus;
  final DateTime  createdAt;
  final DateTime? submittedAt;

  const AppSnippet({
    required this.id,
    required this.applicationNo,
    required this.studentName,
    this.courseName,
    required this.applicationStatus,
    required this.createdAt,
    this.submittedAt,
  });

  factory AppSnippet.fromJson(Map<String, dynamic> j) => AppSnippet(
        id:                j['id'] as int,
        applicationNo:     j['applicationNo']?.toString() ?? '',
        studentName:       j['studentName']?.toString() ?? '',
        courseName:        j['courseName']?.toString(),
        applicationStatus: j['applicationStatus']?.toString() ?? 'SUBMITTED',
        createdAt:         DateTime.parse(j['createdAt'].toString()),
        submittedAt:       j['submittedAt'] != null
                            ? DateTime.tryParse(j['submittedAt'].toString())
                            : null,
      );

  @override List<Object?> get props => [id];
}

class FollowupSnippet extends Equatable {
  final int       followupId;
  final int       enquiryId;
  final String    enquiryNo;
  final String    studentName;
  final DateTime  followupDate;
  final DateTime? nextFollowupDate;
  final String    channel;
  final String?   remarks;

  const FollowupSnippet({
    required this.followupId,
    required this.enquiryId,
    required this.enquiryNo,
    required this.studentName,
    required this.followupDate,
    this.nextFollowupDate,
    this.channel = 'CALL',
    this.remarks,
  });

  factory FollowupSnippet.fromJson(Map<String, dynamic> j) => FollowupSnippet(
        followupId:       j['followupId'] as int,
        enquiryId:        j['enquiryId']  as int,
        enquiryNo:        j['enquiryNo']?.toString() ?? '',
        studentName:      j['studentName']?.toString() ?? '',
        followupDate:     DateTime.parse(j['followupDate'].toString()),
        nextFollowupDate: j['nextFollowupDate'] != null
                            ? DateTime.tryParse(j['nextFollowupDate'].toString())
                            : null,
        channel:          j['channel']?.toString() ?? 'CALL',
        remarks:          j['remarks']?.toString(),
      );

  @override List<Object?> get props => [followupId];
}
