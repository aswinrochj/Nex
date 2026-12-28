import 'package:file_picker/file_picker.dart';

/// Deletes the unencrypted copies that the file picker makes of chosen files.
Future<void> forgetPickedFiles() async {
  try {
    await FilePicker.clearTemporaryFiles();
  } on Object {
    // The next start of the app clears them.
  }
}
