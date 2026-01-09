import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app.dart';
import 'controllers/job_controller.dart';
import 'data/job_application_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init('job_application_box');

  final storage = GetStorage('job_application_box');
  final repository = JobApplicationRepository(storage);
  Get.put(JobController(repository));

  runApp(const JobTrackerApp());
}
