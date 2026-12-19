import 'dart:typed_data';

import 'package:printing/printing.dart';

import '../errors/failures.dart';
import '../errors/result.dart';

/// Sends a PDF to the Windows print dialog (local printers, including
/// "Microsoft Print to PDF"). Behind an interface so Cubits stay testable.
abstract interface class DocumentPrinter {
  /// `true` when printed, `false` when the user cancelled.
  Future<Result<bool>> printPdf(Uint8List bytes, {required String name});
}

/// [DocumentPrinter] using the `printing` plugin. No network access.
final class SystemDocumentPrinter implements DocumentPrinter {
  const SystemDocumentPrinter();

  @override
  Future<Result<bool>> printPdf(Uint8List bytes, {required String name}) async {
    try {
      final printed = await Printing.layoutPdf(
        onLayout: (_) async => bytes,
        name: name,
      );
      return Result.success(printed);
    } on Object catch (error, stackTrace) {
      return Result.failure(
        UnexpectedFailure(
          'Printing failed: $error',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }
}
