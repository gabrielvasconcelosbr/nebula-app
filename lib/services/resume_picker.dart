import 'package:file_picker/file_picker.dart';
import '../models/picked_resume.dart';
import 'resume_rules.dart';

abstract class ResumePicker {
  static ResumePicker instance = FilePickerResumePicker();

  Future<PickedResume?> pick();
}

class FilePickerResumePicker implements ResumePicker {
  @override
  Future<PickedResume?> pick() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: resumeExtensions,
      withData: false,
    );

    if (result == null || result.files.isEmpty) return null;

    final file = result.files.first;

    return PickedResume(name: file.name, sizeBytes: file.size, path: file.path);
  }
}