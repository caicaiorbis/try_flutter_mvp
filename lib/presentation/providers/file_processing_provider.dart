import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/file_processing_repository_impl.dart';
import '../../domain/entities/sql_file.dart';
import '../../domain/repositories/file_processing_repository.dart';

final fileProcessingRepositoryProvider = Provider<FileProcessingRepository>((ref) {
  return FileProcessingRepositoryImpl();
});

final sqlFilesProvider = StateNotifierProvider<SqlFilesNotifier, SqlFilesState>((ref) {
  final repository = ref.watch(fileProcessingRepositoryProvider);
  return SqlFilesNotifier(repository);
});

final processingResultProvider = StateProvider<FileProcessingResult?>((ref) => null);

class SqlFilesState {
  final List<SqlFile> files;
  final bool isLoading;
  final String? error;

  SqlFilesState({
    this.files = const [],
    this.isLoading = false,
    this.error,
  });

  SqlFilesState copyWith({
    List<SqlFile>? files,
    bool? isLoading,
    String? error,
  }) {
    return SqlFilesState(
      files: files ?? this.files,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class SqlFilesNotifier extends StateNotifier<SqlFilesState> {
  final FileProcessingRepository _repository;

  SqlFilesNotifier(this._repository) : super(SqlFilesState());

  Future<void> processLocalDirectory(String path) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final files = await _repository.processLocalDirectory(path);
      state = state.copyWith(files: files, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> processSharePointUrl(String url, String accessToken) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final files = await _repository.processSharePointUrl(url, accessToken);
      state = state.copyWith(files: files, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<FileProcessingResult?> exportFiles(String outputPath) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _repository.exportSqlFiles(state.files, outputPath);
      state = state.copyWith(isLoading: false);
      return result;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return null;
    }
  }

  void clearFiles() {
    state = SqlFilesState();
  }
}
