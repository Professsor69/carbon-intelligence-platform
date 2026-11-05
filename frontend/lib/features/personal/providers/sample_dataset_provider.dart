import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Manages whether synthetic sample data is loaded.
/// Defaults strictly to `false` for real user states.
class SampleDatasetNotifier extends StateNotifier<bool> {
  SampleDatasetNotifier() : super(false);

  void loadSampleData() {
    state = false;
  }

  void loadSampleDataset() {
    state = false;
  }

  void clearSampleData() {
    state = false;
  }

  void clearSampleDataset() {
    state = false;
  }

  void toggle() {
    state = false;
  }
}

final sampleDatasetProvider =
    StateNotifierProvider<SampleDatasetNotifier, bool>((ref) {
  return SampleDatasetNotifier();
});
