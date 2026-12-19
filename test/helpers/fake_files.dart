import 'dart:typed_data';

import 'package:labo_ppa/core/errors/result.dart';
import 'package:labo_ppa/core/files/document_printer.dart';
import 'package:labo_ppa/core/files/file_dialogs.dart';
import 'package:labo_ppa/core/files/folder_opener.dart';

/// [FileDialogs] answering with preset paths and recording saved files.
final class FakeFileDialogs implements FileDialogs {
  String? directoryToPick;
  String? fileToPick;
  String? saveTarget;
  final Map<String, Uint8List> saved = {};

  @override
  Future<String?> pickDirectory({
    required String title,
    String? initial,
  }) async => directoryToPick;

  @override
  Future<String?> pickFile({
    required String title,
    required List<String> extensions,
    String? initialDirectory,
  }) async => fileToPick;

  @override
  Future<String?> saveFile({
    required String title,
    required String suggestedName,
    required List<String> extensions,
    required Uint8List bytes,
    String? initialDirectory,
  }) async {
    final target = saveTarget;
    if (target != null) {
      saved[target] = bytes;
    }
    return target;
  }
}

/// [FolderOpener] that records the folders it was asked to open.
final class FakeFolderOpener implements FolderOpener {
  final List<String> opened = [];

  @override
  Future<Result<void>> open(String path) async {
    opened.add(path);
    return const Result.success(null);
  }
}

/// [DocumentPrinter] that records printed documents.
final class FakeDocumentPrinter implements DocumentPrinter {
  final List<String> printed = [];
  bool accept = true;

  @override
  Future<Result<bool>> printPdf(Uint8List bytes, {required String name}) async {
    if (accept) {
      printed.add(name);
    }
    return Result.success(accept);
  }
}
