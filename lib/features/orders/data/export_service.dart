import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:excel/excel.dart';
import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import 'order_model.dart';

/// Creates, saves, uploads, and opens an order workbook.
class ExportService {
  ExportService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  static const int _maximumUploadBytes = 700 * 1024;
  static const String _sheetName = 'Orders';

  final FirebaseFirestore _firestore;

  Future<ExportResult> exportOrders(List<Order> orders, String status) async {
    try {
      final excel = Excel.createExcel();
      final defaultSheet = excel.getDefaultSheet();
      if (defaultSheet == null) {
        throw const ExportException('Could not create the Excel workbook.');
      }
      excel.rename(defaultSheet, _sheetName);
      excel.appendRow(_sheetName, [
        TextCellValue('Order ID'),
        TextCellValue('Status'),
        TextCellValue('COD'),
        TextCellValue('Weight'),
        TextCellValue('Created On'),
        TextCellValue('Customer Name'),
        TextCellValue('Customer Phone'),
      ]);

      for (final order in orders) {
        excel.appendRow(_sheetName, [
          TextCellValue(order.id),
          TextCellValue(order.status),
          DoubleCellValue(order.cod.toDouble()),
          TextCellValue(order.weight),
          TextCellValue(order.createdOn),
          TextCellValue(order.customer.name),
          TextCellValue(order.customer.phone),
        ]);
      }

      final bytes = excel.save();
      if (bytes == null || bytes.isEmpty) {
        throw const ExportException('Could not create the Excel file.');
      }

      final fileName = _createFileName(status, DateTime.now());
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}${Platform.pathSeparator}$fileName');
      await file.writeAsBytes(bytes, flush: true);

      final uploadSkipped = bytes.length > _maximumUploadBytes;
      if (!uploadSkipped) {
        await _firestore.collection('exports').add({
          'fileName': fileName,
          'status': status,
          'createdAt': FieldValue.serverTimestamp(),
          'fileBase64': base64Encode(bytes),
        });
      }

      final openResult = await OpenFilex.open(
        file.path,
        type:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
      if (openResult.type != ResultType.done) {
        throw ExportException(
          'The file was saved, but could not be opened: ${openResult.message}',
        );
      }

      return ExportResult(
        fileName: fileName,
        uploadedToFirestore: !uploadSkipped,
      );
    } on ExportException {
      rethrow;
    } on FirebaseException catch (error) {
      throw ExportException(
        'Could not upload the export to Firestore: '
        '${error.message ?? 'Please try again.'}',
      );
    } on FileSystemException catch (error) {
      throw ExportException('Could not save the export: ${error.message}');
    } on PlatformException catch (error) {
      throw ExportException(
        'Could not open the exported file: '
        '${error.message ?? 'Please try again.'}',
      );
    }
  }

  String _createFileName(String status, DateTime timestamp) {
    final safeStatus = status.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final safeTimestamp = timestamp
        .toIso8601String()
        .replaceAll(RegExp(r'[-:.]'), '')
        .replaceAll('T', '_')
        .replaceAll('Z', '');
    return 'orders_${safeStatus}_$safeTimestamp.xlsx';
  }
}

/// Describes a saved workbook and whether it was uploaded.
class ExportResult {
  const ExportResult({
    required this.fileName,
    required this.uploadedToFirestore,
  });

  final String fileName;
  final bool uploadedToFirestore;
}

/// Represents an export failure with a message suitable for the UI.
class ExportException implements Exception {
  const ExportException(this.message);

  final String message;
}
