import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:workout_tracker/models/app_state.dart';

const _filename = 'app_state.json';
const _tempFilename = 'app_state.json.tmp';

Future<Directory> _defaultDir() async => getApplicationDocumentsDirectory();

Future<AppState> loadAppState({Directory? directory}) async {
  final dir = directory ?? await _defaultDir();
  final file = File('${dir.path}/$_filename');
  if (!await file.exists()) return AppState.empty();
  final raw = await file.readAsString();
  if (raw.isEmpty) return AppState.empty();
  try {
    return AppState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  } catch (_) {
    return AppState.empty();
  }
}

Future<void> saveAppState(AppState state, {Directory? directory}) async {
  final dir = directory ?? await _defaultDir();
  final tempFile = File('${dir.path}/$_tempFilename');
  final finalFile = File('${dir.path}/$_filename');
  await tempFile.writeAsString(jsonEncode(state.toJson()), flush: true);
  await tempFile.rename(finalFile.path);
}
