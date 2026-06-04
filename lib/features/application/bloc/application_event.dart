// lib/features/application/bloc/application_event.dart

import 'package:equatable/equatable.dart';
import '../data/models/application_model.dart';

abstract class ApplicationEvent extends Equatable {
  const ApplicationEvent();
  @override List<Object?> get props => [];
}

class ApplicationLookupsRequested extends ApplicationEvent {
  final int? academicYearId;
  const ApplicationLookupsRequested({this.academicYearId});
  @override List<Object?> get props => [academicYearId];
}

class ApplicationListRequested extends ApplicationEvent {
  final String? search;
  final String? status;
  final int?    courseId;
  final int?    campusId;
  final int?    academicYearId;
  final int     page;
  final int     pageSize;
  const ApplicationListRequested({
    this.search,
    this.status,
    this.courseId,
    this.campusId,
    this.academicYearId,
    this.page     = 1,
    this.pageSize = 20,
  });
  @override List<Object?> get props =>
      [search, status, courseId, campusId, academicYearId, page, pageSize];
}

class ApplicationDetailRequested extends ApplicationEvent {
  final int applicationId;
  const ApplicationDetailRequested(this.applicationId);
  @override List<Object?> get props => [applicationId];
}

class ApplicationSubmitted extends ApplicationEvent {
  final CreateApplicationRequest request;
  const ApplicationSubmitted(this.request);
  @override List<Object?> get props => [request];
}

class ApplicationUpdated extends ApplicationEvent {
  final int                       id;
  final CreateApplicationRequest  request;
  const ApplicationUpdated(this.id, this.request);
  @override List<Object?> get props => [id];
}

class ApplicationDeleted extends ApplicationEvent {
  final int applicationId;
  const ApplicationDeleted(this.applicationId);
  @override List<Object?> get props => [applicationId];
}

class ApplicationStatusChanged extends ApplicationEvent {
  final int     applicationId;
  final String  newStatus;
  final String? remarks;
  const ApplicationStatusChanged(this.applicationId, this.newStatus, {this.remarks});
  @override List<Object?> get props => [applicationId, newStatus];
}

class ApplicationDocumentsRequested extends ApplicationEvent {
  final int applicationId;
  const ApplicationDocumentsRequested(this.applicationId);
  @override List<Object?> get props => [applicationId];
}

/// Resets transient flags (status, last error) back to a clean state.
class ApplicationReset extends ApplicationEvent {
  const ApplicationReset();
}
