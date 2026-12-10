import 'package:flutter/material.dart';

import 'app.dart';
import 'core/repositories/platform_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ThoughtLeadershipApp(repository: PlatformRepository()));
}
