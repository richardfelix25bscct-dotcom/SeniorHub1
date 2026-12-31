import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'providers/senior_hub_controller.dart';
import 'services/local_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await LocalStorageService.create();
  final controller = SeniorHubController(storage: storage);
  await controller.initialize();
  runApp(SeniorHubApp(controller: controller));
}
