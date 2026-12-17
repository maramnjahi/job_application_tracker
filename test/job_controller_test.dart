import 'package:flutter_test/flutter_test.dart';
import 'package:job_application_tracker/controllers/job_controller.dart';
import 'package:job_application_tracker/data/job_application_repository.dart';
import 'package:job_application_tracker/models/job_application.dart';

/// In-memory stand-in for the GetStorage-backed repository.
class FakeJobRepository implements JobApplicationRepository {
  FakeJobRepository([List<JobApplication> initial = const []])
      : saved = List.of(initial);

  List<JobApplication> saved;
  int saveCount = 0;

  @override
  Future<List<JobApplication>> loadJobs() async => List.of(saved);

  @override
  Future<void> saveJobs(List<JobApplication> jobs) async {
    saveCount++;
    saved = List.of(jobs);
  }
}

JobApplication _job(String id, JobStatus status, DateTime createdAt,
        {DateTime? deadline, DateTime? interview}) =>
    JobApplication(
      id: id,
      company: 'Company $id',
      position: 'Developer',
      status: status,
      createdAt: createdAt,
      deadline: deadline,
      interviewDate: interview,
    );

void main() {
  late FakeJobRepository repository;
  late JobController controller;

  setUp(() async {
    repository = FakeJobRepository();
    controller = JobController(repository)..onInit();
    await Future<void>.delayed(Duration.zero);
  });

  test('loads stored jobs on init', () async {
    repository = FakeJobRepository([_job('a', JobStatus.applied, DateTime(2026))]);
    controller = JobController(repository)..onInit();
    await Future<void>.delayed(Duration.zero);

    expect(controller.jobs.map((j) => j.id), ['a']);
  });

  test('keeps the newest job first and persists each change', () {
    controller.addJob(_job('old', JobStatus.applied, DateTime(2026, 1, 1)));
    controller.addJob(_job('new', JobStatus.applied, DateTime(2026, 2, 1)));

    expect(controller.jobs.map((j) => j.id), ['new', 'old']);
    expect(repository.saveCount, 2);
    expect(repository.saved.length, 2);
  });

  test('filters by status and clears the filter', () {
    controller.addJob(_job('a', JobStatus.applied, DateTime(2026, 1, 1)));
    controller.addJob(_job('b', JobStatus.offer, DateTime(2026, 1, 2)));

    controller.setFilter(JobStatus.offer);
    expect(controller.filteredJobs.map((j) => j.id), ['b']);

    controller.setFilter(null);
    expect(controller.filteredJobs.length, 2);
  });

  test('updates an existing job and ignores unknown ids', () {
    final job = _job('a', JobStatus.applied, DateTime(2026, 1, 1));
    controller.addJob(job);

    controller.updateJob(job.copyWith(status: JobStatus.rejected));
    controller.updateJob(_job('missing', JobStatus.offer, DateTime(2026)));

    expect(controller.jobs.single.status, JobStatus.rejected);
  });

  test('deletes a job', () {
    controller.addJob(_job('a', JobStatus.applied, DateTime(2026, 1, 1)));
    controller.deleteJob('a');

    expect(controller.jobs, isEmpty);
    expect(repository.saved, isEmpty);
  });

  test('groups deadlines and interviews by calendar day, ignoring the time', () {
    controller.addJob(_job('a', JobStatus.interviewing, DateTime(2026, 1, 1),
        deadline: DateTime(2026, 3, 10, 9), interview: DateTime(2026, 3, 12, 15)));
    controller.addJob(_job('b', JobStatus.applied, DateTime(2026, 1, 2),
        deadline: DateTime(2026, 3, 10, 18)));

    expect(controller.eventsForDay(DateTime(2026, 3, 10)).map((j) => j.id),
        unorderedEquals(['a', 'b']));
    expect(controller.eventsForDay(DateTime(2026, 3, 12)).single.id, 'a');
    expect(controller.eventsByDay.keys.length, 2);
  });
}
