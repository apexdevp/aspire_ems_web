// lib/features/enquiry/data/models/enquiry_model.dart
//
// Data Transfer Objects for the enquiry feature.
// Mirrors EnquiryResponseDto from the .NET API.

import 'package:equatable/equatable.dart';

class EnquiryModel extends Equatable {
  final int       id;
  final String    publicId;
  final String    enquiryNo;
  final DateTime  enquiryDate;
  final String    studentName;
  final String    mobile;
  final String?   email;
  final int       courseId;
  final String?   courseName;
  final int       campusId;
  final String?   campusName;
  final int       academicYearId;
  final String?   academicYearName;
  final int       sourceId;
  final String?   sourceName;
  final int?      counsellorId;
  final String    enquiryStatus;
  final bool      duplicateFlag;
  final int       followupCount;
  final DateTime? lastFollowupAt;
  final DateTime  createdAt;
  final DateTime  updatedAt;

  const EnquiryModel({
    required this.id,
    required this.publicId,
    required this.enquiryNo,
    required this.enquiryDate,
    required this.studentName,
    required this.mobile,
    this.email,
    required this.courseId,
    this.courseName,
    required this.campusId,
    this.campusName,
    required this.academicYearId,
    this.academicYearName,
    required this.sourceId,
    this.sourceName,
    this.counsellorId,
    required this.enquiryStatus,
    required this.duplicateFlag,
    required this.followupCount,
    this.lastFollowupAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory EnquiryModel.fromJson(Map<String, dynamic> j) => EnquiryModel(
        id:               j['id'] as int,
        publicId:         j['publicId']?.toString() ?? '',
        enquiryNo:        j['enquiryNo']?.toString() ?? '',
        enquiryDate:      DateTime.parse(j['enquiryDate'].toString()),
        studentName:      j['studentName']?.toString() ?? '',
        mobile:           j['mobile']?.toString() ?? '',
        email:            j['email']?.toString(),
        courseId:         j['courseId']  as int? ?? 0,
        courseName:       j['courseName']?.toString(),
        campusId:         j['campusId']  as int? ?? 0,
        campusName:       j['campusName']?.toString(),
        academicYearId:   j['academicYearId']  as int? ?? 0,
        academicYearName: j['academicYearName']?.toString(),
        sourceId:         j['sourceId']  as int? ?? 0,
        sourceName:       j['sourceName']?.toString(),
        counsellorId:     j['counsellorId'] as int?,
        enquiryStatus:    j['enquiryStatus']?.toString() ?? 'OPEN',
        duplicateFlag:    j['duplicateFlag'] as bool? ?? false,
        followupCount:    j['followupCount'] as int? ?? 0,
        lastFollowupAt:   j['lastFollowupAt'] != null
                            ? DateTime.tryParse(j['lastFollowupAt'].toString())
                            : null,
        createdAt:        DateTime.parse(j['createdAt'].toString()),
        updatedAt:        DateTime.parse(j['updatedAt'].toString()),
      );

  Map<String, dynamic> toJson() => {
        'id':               id,
        'publicId':         publicId,
        'enquiryNo':        enquiryNo,
        'enquiryDate':      enquiryDate.toIso8601String(),
        'studentName':      studentName,
        'mobile':           mobile,
        'email':            email,
        'courseId':         courseId,
        'courseName':       courseName,
        'campusId':         campusId,
        'campusName':       campusName,
        'academicYearId':   academicYearId,
        'academicYearName': academicYearName,
        'sourceId':         sourceId,
        'sourceName':       sourceName,
        'counsellorId':     counsellorId,
        'enquiryStatus':    enquiryStatus,
        'duplicateFlag':    duplicateFlag,
        'followupCount':    followupCount,
        'lastFollowupAt':   lastFollowupAt?.toIso8601String(),
        'createdAt':        createdAt.toIso8601String(),
        'updatedAt':        updatedAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [id, enquiryNo, updatedAt];
}

// ─── Create request payload ────────────────────────────────────────────
class CreateEnquiryRequest {
  final String   studentName;
  final String   mobile;
  final String?  email;
  final int      courseId;
  final int      campusId;
  final int      academicYearId;
  final int      sourceId;
  final int?     counsellorId;
  final String?  remarks;
  final DateTime? enquiryDate;

  const CreateEnquiryRequest({
    required this.studentName,
    required this.mobile,
    this.email,
    required this.courseId,
    required this.campusId,
    required this.academicYearId,
    required this.sourceId,
    this.counsellorId,
    this.remarks,
    this.enquiryDate,
  });

  Map<String, dynamic> toJson() => {
        'studentName':    studentName,
        'mobile':         mobile,
        if (email != null && email!.isNotEmpty) 'email': email,
        'courseId':       courseId,
        'campusId':       campusId,
        'academicYearId': academicYearId,
        'sourceId':       sourceId,
        if (counsellorId != null) 'counsellorId': counsellorId,
        if (remarks != null && remarks!.isNotEmpty) 'remarks': remarks,
        if (enquiryDate != null) 'enquiryDate': enquiryDate!.toIso8601String(),
      };
}

// ─── Lookup item (drop-down option) ────────────────────────────────────
class LookupItem extends Equatable {
  final int     id;
  final String  name;
  final String? code;

  const LookupItem({required this.id, required this.name, this.code});

  factory LookupItem.fromJson(Map<String, dynamic> j) => LookupItem(
        id:   j['id']   as int,
        name: j['name']?.toString() ?? '',
        code: j['code']?.toString(),
      );

  @override
  List<Object?> get props => [id, name];
}

class EnquiryLookups {
  final List<LookupItem> courses;
  final List<LookupItem> campuses;
  final List<LookupItem> academicYears;
  final List<LookupItem> sources;
  final List<LookupItem> stages;

  const EnquiryLookups({
    this.courses       = const [],
    this.campuses      = const [],
    this.academicYears = const [],
    this.sources       = const [],
    this.stages        = const [],
  });

  factory EnquiryLookups.fromJson(Map<String, dynamic> j) {
    List<LookupItem> parse(dynamic raw) => (raw as List? ?? [])
        .map((e) => LookupItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return EnquiryLookups(
      courses:       parse(j['courses']),
      campuses:      parse(j['campuses']),
      academicYears: parse(j['academicYears']),
      sources:       parse(j['sources']),
      stages:        parse(j['stages']),
    );
  }
}

// ─── Followup ──────────────────────────────────────────────────────────
class FollowupModel extends Equatable {
  final int       id;
  final int       enquiryId;
  final int       stageId;
  final String?   stageName;
  final int       counsellorId;
  final DateTime  followupDate;
  final DateTime? nextFollowupDate;
  final String    channel;
  final String?   remarks;
  final DateTime  createdAt;

  const FollowupModel({
    required this.id,
    required this.enquiryId,
    required this.stageId,
    this.stageName,
    required this.counsellorId,
    required this.followupDate,
    this.nextFollowupDate,
    required this.channel,
    this.remarks,
    required this.createdAt,
  });

  factory FollowupModel.fromJson(Map<String, dynamic> j) => FollowupModel(
        id:               j['id'] as int,
        enquiryId:        j['enquiryId'] as int,
        stageId:          j['stageId'] as int,
        stageName:        j['stageName']?.toString(),
        counsellorId:     j['counsellorId'] as int,
        followupDate:     DateTime.parse(j['followupDate'].toString()),
        nextFollowupDate: j['nextFollowupDate'] != null
                            ? DateTime.tryParse(j['nextFollowupDate'].toString())
                            : null,
        channel:          j['channel']?.toString() ?? 'CALL',
        remarks:          j['remarks']?.toString(),
        createdAt:        DateTime.parse(j['createdAt'].toString()),
      );

  @override
  List<Object?> get props => [id];
}

// ─── Paged list result ─────────────────────────────────────────────────
class PagedEnquiries {
  final List<EnquiryModel> items;
  final int page;
  final int pageSize;
  final int total;
  final int totalPages;

  const PagedEnquiries({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
    required this.totalPages,
  });

  factory PagedEnquiries.fromJson(Map<String, dynamic> j) => PagedEnquiries(
        items:      (j['items'] as List? ?? [])
                      .map((e) => EnquiryModel.fromJson(Map<String, dynamic>.from(e as Map)))
                      .toList(),
        page:       j['page']       as int? ?? 1,
        pageSize:   j['pageSize']   as int? ?? 20,
        total:      j['total']      as int? ?? 0,
        totalPages: j['totalPages'] as int? ?? 0,
      );
}
