import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Manages whether the Figma sample dataset is loaded into the platform.
/// Defaults to `false` so newly logged-in users start with a clean empty state.
class SampleDatasetNotifier extends StateNotifier<bool> {
  SampleDatasetNotifier() : super(false);

  void loadSampleData() {
    state = true;
  }

  void loadSampleDataset() {
    state = true;
  }

  void clearSampleData() {
    state = false;
  }

  void clearSampleDataset() {
    state = false;
  }

  void toggle() {
    state = !state;
  }
}

final sampleDatasetProvider =
    StateNotifierProvider<SampleDatasetNotifier, bool>((ref) {
  return SampleDatasetNotifier();
});
