import 'package:flutter_test/flutter_test.dart';
import 'package:job_application_tracker/models/job_application.dart';

void main() {
  group('JobApplication', () {
    final job = JobApplication(
      id: '1',
      company: 'Acme',
      position: 'Mobile Developer',
      status: JobStatus.interviewing,
      createdAt: DateTime(2026, 1, 5, 10),
      deadline: DateTime(2026, 1, 20),
      notes: 'Second round',
    );

    test('survives a JSON round trip', () {
      final restored = JobApplication.fromJson(job.toJson());

      expect(restored.id, job.id);
      expect(restored.company, job.company);
      expect(restored.status, JobStatus.interviewing);
      expect(restored.createdAt, job.createdAt);
      expect(restored.deadline, job.deadline);
      expect(restored.interviewDate, isNull);
      expect(restored.notes, job.notes);
    });

    test('falls back to Applied for an unknown stored status', () {
      expect(JobStatusX.fromString('archived'), JobStatus.applied);
    });

    test('ignores empty or malformed optional dates', () {
      final json = job.toJson()
        ..['deadline'] = ''
        ..['interviewDate'] = 'not-a-date';

      final restored = JobApplication.fromJson(json);

      expect(restored.deadline, isNull);
      expect(restored.interviewDate, isNull);
    });

    test('copyWith changes only the given fields', () {
      final updated = job.copyWith(status: JobStatus.offer);

      expect(updated.status, JobStatus.offer);
      expect(updated.company, job.company);
      expect(updated.createdAt, job.createdAt);
    });
  });
}
