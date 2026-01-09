import 'package:get_storage/get_storage.dart';

import '../models/job_application.dart';

class JobApplicationRepository {
  JobApplicationRepository(this._storage);

  final GetStorage _storage;
  static const String jobsKey = 'jobs';

  Future<List<JobApplication>> loadJobs() async {
    final data = _storage.read(jobsKey);
   
    if (data is List) {
      return data
          .whereType<Map>()
          .map((raw) => JobApplication.fromJson(Map<String, dynamic>.from(raw)))
          .toList();
    }
    return [];
  }

  Future<void> saveJobs(List<JobApplication> jobs) async {
    final payload = jobs.map((job) => job.toJson()).toList();
    await _storage.write(jobsKey, payload);
  }
}
