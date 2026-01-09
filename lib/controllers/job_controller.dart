import 'package:get/get.dart';

import '../data/job_application_repository.dart';
import '../models/job_application.dart';

class JobController extends GetxController {
  JobController(this._repository);

  final JobApplicationRepository _repository;

  final RxList<JobApplication> jobs = <JobApplication>[].obs;
  final Rxn<JobStatus> statusFilter = Rxn<JobStatus>();
  final Rx<DateTime> selectedDay = DateTime.now().obs;
  final Rx<DateTime> focusedDay = DateTime.now().obs;

  @override
  void onInit() {
    super.onInit();
    _loadJobs();
  }

  List<JobApplication> get filteredJobs {
    final filter = statusFilter.value;
    if (filter == null) return jobs;
    return jobs.where((job) => job.status == filter).toList();
  }

  Future<void> _loadJobs() async {
    final loaded = await _repository.loadJobs();
    jobs.assignAll(loaded);
    
  }

  Future<void> _persist() async {
    await _repository.saveJobs(jobs);
    
  }

  void setFilter(JobStatus? status) {
    statusFilter.value = status;
  }

  void addJob(JobApplication job) {
    jobs.add(job);
    jobs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _persist();
  }

  void updateJob(JobApplication updated) {
    final index = jobs.indexWhere((job) => job.id == updated.id);
    if (index == -1) return;
    jobs[index] = updated;
    jobs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    jobs.refresh();
    _persist();
  }

  void deleteJob(String id) {
    jobs.removeWhere((job) => job.id == id);
    _persist();
  }

  void setCalendarDay(DateTime selected, DateTime focused) {
    selectedDay.value = selected;
    focusedDay.value = focused;
  }

  List<JobApplication> eventsForDay(DateTime day) {
    final target = _dateOnly(day);
    return jobs.where((job) {
      final deadline = job.deadline;
      final interview = job.interviewDate;
      if (deadline != null && _dateOnly(deadline) == target) return true;
      if (interview != null && _dateOnly(interview) == target) return true;
      return false;
    }).toList();
  }

  Map<DateTime, List<JobApplication>> get eventsByDay {
    final Map<DateTime, List<JobApplication>> grouped = {};
    for (final job in jobs) {
      final dates = <DateTime>[];
      if (job.deadline != null) dates.add(_dateOnly(job.deadline!));
      if (job.interviewDate != null) dates.add(_dateOnly(job.interviewDate!));
      for (final date in dates) {
        grouped.putIfAbsent(date, () => []).add(job);
      }
    }
    return grouped;
  }
}

DateTime _dateOnly(DateTime date) => DateTime.utc(date.year, date.month, date.day);
