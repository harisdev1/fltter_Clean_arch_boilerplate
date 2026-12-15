import 'dart:convert';

import 'package:injectable/injectable.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../models/task_dto.dart';

@lazySingleton
class TaskLocalDataSource {
  TaskLocalDataSource(this._storage);
  final LocalStorage _storage;
  static const _key = 'taskline.tasks.v1';

  Future<List<TaskDto>> load() async {
    try {
      final raw = await _storage.read(_key);
      if (raw == null) return const [];
      final json = jsonDecode(raw);
      if (json is! List ||
          json.any(
            (item) =>
                item is! Map<String, dynamic> ||
                item['id'] is! String ||
                item['title'] is! String ||
                item['done'] is! bool,
          )) {
        throw const FormatException('Invalid stored tasks');
      }
      return json.cast<Map<String, dynamic>>().map(TaskDto.fromJson).toList();
    } on Exception {
      throw const CacheException();
    }
  }

  Future<void> save(List<TaskDto> tasks) async {
    try {
      await _storage.write(
        _key,
        jsonEncode(tasks.map((task) => task.toJson()).toList()),
      );
    } on Exception {
      throw const CacheException();
    }
  }
}
