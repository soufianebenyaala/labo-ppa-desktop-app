import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Native Windows file dialogs, behind an interface so that Cubits stay
/// testable. All dialogs are local; nothing here touches the network.
abstract interface class FileDialogs {
  /// Asks for a folder. Returns its path, or `null` if cancelled.
  Future<String?> pickDirectory({required String title, String? initial});

  /// Asks for one file with one of [extensions] (without dot). Returns its
  /// path, or `null` if cancelled.
  Future<String?> pickFile({
    required String title,
    required List<String> extensions,
    String? initialDirectory,
  });

  /// "Enregistrer sous": writes [bytes] where the user chooses. Returns the
  /// written path, or `null` if cancelled.
  Future<String?> saveFile({
    required String title,
    required String suggestedName,
    required List<String> extensions,
    required Uint8List bytes,
    String? initialDirectory,
  });
}

/// [FileDialogs] using the `file_picker` plugin.
final class NativeFileDialogs implements FileDialogs {
  const NativeFileDialogs();

  @override
  Future<String?> pickDirectory({
    required String title,
    String? initial,
  }) async {
    final uri = await FilePicker.pickDirectory(
      dialogTitle: title,
      initialDirectory: initial,
    );
    return _path(uri);
  }

  @override
  Future<String?> pickFile({
    required String title,
    required List<String> extensions,
    String? initialDirectory,
  }) async {
    final file = await FilePicker.pickFile(
      dialogTitle: title,
      initialDirectory: initialDirectory,
      type: FileType.custom,
      allowedExtensions: extensions,
    );
    return file?.path;
  }

  @override
  Future<String?> saveFile({
    required String title,
    required String suggestedName,
    required List<String> extensions,
    required Uint8List bytes,
    String? initialDirectory,
  }) async {
    final uri = await FilePicker.saveFile(
      dialogTitle: title,
      fileName: suggestedName,
      bytes: bytes,
      initialDirectory: initialDirectory,
      windowsOptions: WindowsOptions(saveExtensions: extensions),
      linuxOptions: LinuxOptions(saveExtensions: extensions),
    );
    return _path(uri);
  }

  static String? _path(Uri? uri) => uri == null || uri.scheme != 'file'
      ? null
      : uri.toFilePath(windows: Platform.isWindows);
}
