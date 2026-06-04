// lib/features/application/data/models/application_model.dart
//
// Data Transfer Objects for the application feature.
// Mirrors ApplicationResponseDto + sub-DTOs from the .NET API.

import 'package:equatable/equatable.dart';

// ─── Root model ────────────────────────────────────────────────────────
class ApplicationModel extends Equatable {
  final int       id;
  final String    publicId;
  final String    applicationNo;
  final DateTime  applicationDate;
  final int?      enquiryId;
  final String?   enquiryNo;

  final int       academicYearId;
  final String?   academicYearName;
  final int       courseId;
  final String?   courseName;
  final int?      campusId;
  final String?   campusName;
  final int?      roundId;
  final String?   roundName;

  final String    studentName;
  final String    mobile;
  final String?   email;

  final String    applicationStatus;     // DRAFT | SUBMITTED | UNDER_REVIEW | …
  final DateTime? submittedAt;
  final DateTime? verifiedAt;
  final DateTime? approvedAt;
  final String?   rejectionReason;
  final String?   acknowledgementNo;

  final ApplicantPersonalModel?       personal;
  final List<ApplicantAcademicModel>  academics;
  final List<ApplicantGuardianModel>  guardians;
  final List<ApplicationDocumentModel> documents;

  final DateTime  createdAt;
  final DateTime  updatedAt;

  const ApplicationModel({
    required this.id,
    required this.publicId,
    required this.applicationNo,
    required this.applicationDate,
    this.enquiryId,
    this.enquiryNo,
    required this.academicYearId,
    this.academicYearName,
    required this.courseId,
    this.courseName,
    this.campusId,
    this.campusName,
    this.roundId,
    this.roundName,
    required this.studentName,
    required this.mobile,
    this.email,
    required this.applicationStatus,
    this.submittedAt,
    this.verifiedAt,
    this.approvedAt,
    this.rejectionReason,
    this.acknowledgementNo,
    this.personal,
    this.academics = const [],
    this.guardians = const [],
    this.documents = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> j) => ApplicationModel(
        id:               j['id'] as int,
        publicId:         j['publicId']?.toString() ?? '',
        applicationNo:    j['applicationNo']?.toString() ?? '',
        applicationDate:  DateTime.parse(j['applicationDate'].toString()),
        enquiryId:        j['enquiryId'] as int?,
        enquiryNo:        j['enquiryNo']?.toString(),
        academicYearId:   j['academicYearId']   as int? ?? 0,
        academicYearName: j['academicYearName']?.toString(),
        courseId:         j['courseId']         as int? ?? 0,
        courseName:       j['courseName']?.toString(),
        campusId:         j['campusId']         as int?,
        campusName:       j['campusName']?.toString(),
        roundId:          j['roundId']          as int?,
        roundName:        j['roundName']?.toString(),
        studentName:      j['studentName']?.toString() ?? '',
        mobile:           j['mobile']?.toString() ?? '',
        email:            j['email']?.toString(),
        applicationStatus:j['applicationStatus']?.toString() ?? 'DRAFT',
        submittedAt:      _parseDt(j['submittedAt']),
        verifiedAt:       _parseDt(j['verifiedAt']),
        approvedAt:       _parseDt(j['approvedAt']),
        rejectionReason:  j['rejectionReason']?.toString(),
        acknowledgementNo:j['acknowledgementNo']?.toString(),
        personal:         j['personal'] is Map
                            ? ApplicantPersonalModel.fromJson(Map<String,dynamic>.from(j['personal'] as Map))
                            : null,
        academics:        (j['academics'] as List? ?? [])
                            .map((e) => ApplicantAcademicModel.fromJson(Map<String,dynamic>.from(e as Map)))
                            .toList(),
        guardians:        (j['guardians'] as List? ?? [])
                            .map((e) => ApplicantGuardianModel.fromJson(Map<String,dynamic>.from(e as Map)))
                            .toList(),
        documents:        (j['documents'] as List? ?? [])
                            .map((e) => ApplicationDocumentModel.fromJson(Map<String,dynamic>.from(e as Map)))
                            .toList(),
        createdAt:        DateTime.parse(j['createdAt'].toString()),
        updatedAt:        DateTime.parse(j['updatedAt'].toString()),
      );

  @override
  List<Object?> get props => [id, applicationNo, applicationStatus, updatedAt];
}

// ─── Sub-models ────────────────────────────────────────────────────────
class ApplicantPersonalModel extends Equatable {
  final DateTime dob;
  final String   gender;
  final String?  category;
  final String?  religion;
  final String?  caste;
  final String   nationality;
  final String?  domicileState;
  final String?  addressLine;
  final String?  city;
  final String?  pincode;
  final bool     disabilityFlag;
  final String?  pwdType;
  final String?  bloodGroup;
  final String?  aadharNo;

  const ApplicantPersonalModel({
    required this.dob,
    required this.gender,
    this.category,
    this.religion,
    this.caste,
    this.nationality = 'Indian',
    this.domicileState,
    this.addressLine,
    this.city,
    this.pincode,
    this.disabilityFlag = false,
    this.pwdType,
    this.bloodGroup,
    this.aadharNo,
  });

  factory ApplicantPersonalModel.fromJson(Map<String, dynamic> j) => ApplicantPersonalModel(
        dob:            DateTime.parse(j['dob'].toString()),
        gender:         j['gender']?.toString() ?? '',
        category:       j['category']?.toString(),
        religion:       j['religion']?.toString(),
        caste:          j['caste']?.toString(),
        nationality:    j['nationality']?.toString() ?? 'Indian',
        domicileState:  j['domicileState']?.toString(),
        addressLine:    j['addressLine']?.toString(),
        city:           j['city']?.toString(),
        pincode:        j['pincode']?.toString(),
        disabilityFlag: j['disabilityFlag'] as bool? ?? false,
        pwdType:        j['pwdType']?.toString(),
        bloodGroup:     j['bloodGroup']?.toString(),
        aadharNo:       j['aadharNo']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'dob':           dob.toIso8601String().split('T').first,
        'gender':        gender,
        'category':      category,
        'religion':      religion,
        'caste':         caste,
        'nationality':   nationality,
        'domicileState': domicileState,
        'addressLine':   addressLine,
        'city':          city,
        'pincode':       pincode,
        'disabilityFlag':disabilityFlag,
        'pwdType':       pwdType,
        'bloodGroup':    bloodGroup,
        'aadharNo':      aadharNo,
      };

  @override
  List<Object?> get props => [dob, gender, category, nationality];
}

class ApplicantAcademicModel extends Equatable {
  final String   examName;
  final String?  board;
  final String?  institution;
  final int      passingYear;
  final double?  percentage;
  final double?  cgpa;
  final double?  cetScore;
  final int?     meritRank;
  final String?  rollNo;
  final bool     isPrimary;

  const ApplicantAcademicModel({
    required this.examName,
    this.board,
    this.institution,
    required this.passingYear,
    this.percentage,
    this.cgpa,
    this.cetScore,
    this.meritRank,
    this.rollNo,
    this.isPrimary = true,
  });

  factory ApplicantAcademicModel.fromJson(Map<String, dynamic> j) => ApplicantAcademicModel(
        examName:    j['examName']?.toString() ?? '',
        board:       j['board']?.toString(),
        institution: j['institution']?.toString(),
        passingYear: j['passingYear'] as int? ?? DateTime.now().year,
        percentage:  _parseNum(j['percentage']),
        cgpa:        _parseNum(j['cgpa']),
        cetScore:    _parseNum(j['cetScore']),
        meritRank:   j['meritRank'] as int?,
        rollNo:      j['rollNo']?.toString(),
        isPrimary:   j['isPrimary'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'examName':    examName,
        'board':       board,
        'institution': institution,
        'passingYear': passingYear,
        'percentage':  percentage,
        'cgpa':        cgpa,
        'cetScore':    cetScore,
        'meritRank':   meritRank,
        'rollNo':      rollNo,
        'isPrimary':   isPrimary,
      };

  @override
  List<Object?> get props => [examName, passingYear];
}

class ApplicantGuardianModel extends Equatable {
  final String   guardianType;
  final String   name;
  final String   mobile;
  final String?  email;
  final String?  occupation;
  final double?  annualIncome;
  final bool     isPrimary;

  const ApplicantGuardianModel({
    required this.guardianType,
    required this.name,
    required this.mobile,
    this.email,
    this.occupation,
    this.annualIncome,
    this.isPrimary = true,
  });

  factory ApplicantGuardianModel.fromJson(Map<String, dynamic> j) => ApplicantGuardianModel(
        guardianType: j['guardianType']?.toString() ?? 'Father',
        name:         j['name']?.toString() ?? '',
        mobile:       j['mobile']?.toString() ?? '',
        email:        j['email']?.toString(),
        occupation:   j['occupation']?.toString(),
        annualIncome: _parseNum(j['annualIncome']),
        isPrimary:    j['isPrimary'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'guardianType': guardianType,
        'name':         name,
        'mobile':       mobile,
        'email':        email,
        'occupation':   occupation,
        'annualIncome': annualIncome,
        'isPrimary':    isPrimary,
      };

  @override
  List<Object?> get props => [guardianType, name, mobile];
}

class ApplicationDocumentModel extends Equatable {
  final int      id;
  final int      documentTypeId;
  final String?  documentTypeCode;
  final String?  documentTypeName;
  final String   originalFilename;
  final String?  mimeType;
  final int?     sizeBytes;
  final DateTime uploadDate;
  final String   verificationStatus;
  final String?  verificationRemarks;

  const ApplicationDocumentModel({
    required this.id,
    required this.documentTypeId,
    this.documentTypeCode,
    this.documentTypeName,
    required this.originalFilename,
    this.mimeType,
    this.sizeBytes,
    required this.uploadDate,
    required this.verificationStatus,
    this.verificationRemarks,
  });

  factory ApplicationDocumentModel.fromJson(Map<String, dynamic> j) => ApplicationDocumentModel(
        id:                  j['id'] as int,
        documentTypeId:      j['documentTypeId'] as int? ?? 0,
        documentTypeCode:    j['documentTypeCode']?.toString(),
        documentTypeName:    j['documentTypeName']?.toString(),
        originalFilename:    j['originalFilename']?.toString() ?? '',
        mimeType:            j['mimeType']?.toString(),
        sizeBytes:           j['sizeBytes'] is int ? j['sizeBytes'] as int : null,
        uploadDate:          DateTime.parse(j['uploadDate'].toString()),
        verificationStatus:  j['verificationStatus']?.toString() ?? 'PENDING',
        verificationRemarks: j['verificationRemarks']?.toString(),
      );

  @override
  List<Object?> get props => [id, verificationStatus];
}

// ─── List item (for paged lists, lighter than full model) ──────────────
class ApplicationListItem extends Equatable {
  final int       id;
  final String    applicationNo;
  final DateTime  applicationDate;
  final String    studentName;
  final String    mobile;
  final String?   email;
  final String?   courseName;
  final String?   academicYearName;
  final String    applicationStatus;
  final DateTime  createdAt;

  const ApplicationListItem({
    required this.id,
    required this.applicationNo,
    required this.applicationDate,
    required this.studentName,
    required this.mobile,
    this.email,
    this.courseName,
    this.academicYearName,
    required this.applicationStatus,
    required this.createdAt,
  });

  factory ApplicationListItem.fromJson(Map<String, dynamic> j) => ApplicationListItem(
        id:               j['id'] as int,
        applicationNo:    j['applicationNo']?.toString() ?? '',
        applicationDate:  DateTime.parse(j['applicationDate'].toString()),
        studentName:      j['studentName']?.toString() ?? '',
        mobile:           j['mobile']?.toString() ?? '',
        email:            j['email']?.toString(),
        courseName:       j['courseName']?.toString(),
        academicYearName: j['academicYearName']?.toString(),
        applicationStatus:j['applicationStatus']?.toString() ?? 'DRAFT',
        createdAt:        DateTime.parse(j['createdAt'].toString()),
      );

  @override
  List<Object?> get props => [id];
}

class PagedApplications {
  final List<ApplicationListItem> items;
  final int page, pageSize, total, totalPages;

  const PagedApplications({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
    required this.totalPages,
  });

  factory PagedApplications.fromJson(Map<String, dynamic> j) => PagedApplications(
        items:      (j['items'] as List? ?? [])
                      .map((e) => ApplicationListItem.fromJson(Map<String,dynamic>.from(e as Map)))
                      .toList(),
        page:       j['page']       as int? ?? 1,
        pageSize:   j['pageSize']   as int? ?? 20,
        total:      j['total']      as int? ?? 0,
        totalPages: j['totalPages'] as int? ?? 0,
      );
}

// ─── Lookups ───────────────────────────────────────────────────────────
class ApplicationLookups {
  final List<LookupItem>      courses;
  final List<LookupItem>      campuses;
  final List<LookupItem>      academicYears;
  final List<LookupItem>      rounds;
  final List<DocumentTypeItem> documentTypes;
  final List<String>          categories;
  final List<String>          guardianTypes;
  final List<String>          states;

  const ApplicationLookups({
    this.courses       = const [],
    this.campuses      = const [],
    this.academicYears = const [],
    this.rounds        = const [],
    this.documentTypes = const [],
    this.categories    = const [],
    this.guardianTypes = const [],
    this.states        = const [],
  });

  factory ApplicationLookups.fromJson(Map<String, dynamic> j) {
    List<LookupItem> parseList(dynamic raw) => (raw as List? ?? [])
        .map((e) => LookupItem.fromJson(Map<String,dynamic>.from(e as Map)))
        .toList();
    return ApplicationLookups(
      courses:       parseList(j['courses']),
      campuses:      parseList(j['campuses']),
      academicYears: parseList(j['academicYears']),
      rounds:        parseList(j['rounds']),
      documentTypes: (j['documentTypes'] as List? ?? [])
                       .map((e) => DocumentTypeItem.fromJson(Map<String,dynamic>.from(e as Map)))
                       .toList(),
      categories:    List<String>.from(j['categories']    as List? ?? const []),
      guardianTypes: List<String>.from(j['guardianTypes'] as List? ?? const []),
      states:        List<String>.from(j['states']        as List? ?? const []),
    );
  }
}

class LookupItem extends Equatable {
  final int     id;
  final String  name;
  final String? code;
  const LookupItem({required this.id, required this.name, this.code});
  factory LookupItem.fromJson(Map<String, dynamic> j) => LookupItem(
        id:   j['id'] as int,
        name: j['name']?.toString() ?? '',
        code: j['code']?.toString(),
      );
  @override List<Object?> get props => [id, name];
}

class DocumentTypeItem extends Equatable {
  final int     id;
  final String  code;
  final String  name;
  final String? category;
  final bool    isMandatory;
  final String? allowedFormats;
  final int?    maxSizeKb;

  const DocumentTypeItem({
    required this.id,
    required this.code,
    required this.name,
    this.category,
    this.isMandatory = false,
    this.allowedFormats,
    this.maxSizeKb,
  });

  factory DocumentTypeItem.fromJson(Map<String, dynamic> j) => DocumentTypeItem(
        id:             j['id'] as int,
        code:           j['code']?.toString() ?? '',
        name:           j['name']?.toString() ?? '',
        category:       j['category']?.toString(),
        isMandatory:    j['isMandatory'] as bool? ?? false,
        allowedFormats: j['allowedFormats']?.toString(),
        maxSizeKb:      j['maxSizeKb'] as int?,
      );

  @override List<Object?> get props => [id, code];
}

// ─── Create request (sent to POST /applications) ───────────────────────
class CreateApplicationRequest {
  final int?     enquiryId;
  final int      academicYearId;
  final int      courseId;
  final int?     campusId;
  final int?     roundId;
  final String   studentName;
  final String   mobile;
  final String?  email;
  final bool     submit;
  final ApplicantPersonalModel        personal;
  final List<ApplicantAcademicModel>  academics;
  final List<ApplicantGuardianModel>  guardians;

  const CreateApplicationRequest({
    this.enquiryId,
    required this.academicYearId,
    required this.courseId,
    this.campusId,
    this.roundId,
    required this.studentName,
    required this.mobile,
    this.email,
    this.submit = true,
    required this.personal,
    required this.academics,
    required this.guardians,
  });

  Map<String, dynamic> toJson() => {
        'enquiryId':      enquiryId,
        'academicYearId': academicYearId,
        'courseId':       courseId,
        'campusId':       campusId,
        'roundId':        roundId,
        'studentName':    studentName,
        'mobile':         mobile,
        'email':          email,
        'submit':         submit,
        'personal':       personal.toJson(),
        'academics':      academics.map((a) => a.toJson()).toList(),
        'guardians':      guardians.map((g) => g.toJson()).toList(),
      };
}

// ─── Helpers ───────────────────────────────────────────────────────────
DateTime? _parseDt(dynamic raw) {
  if (raw == null) return null;
  return DateTime.tryParse(raw.toString());
}

double? _parseNum(dynamic raw) {
  if (raw == null) return null;
  if (raw is num)   return raw.toDouble();
  return double.tryParse(raw.toString());
}
