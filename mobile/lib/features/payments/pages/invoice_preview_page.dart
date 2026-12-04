import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../services/payment_service.dart';

class InvoicePreviewPage extends StatefulWidget {
  final int serviceOrderId;
  final String? invoiceNumber;

  const InvoicePreviewPage({
    super.key,
    required this.serviceOrderId,
    this.invoiceNumber,
  });

  @override
  State<InvoicePreviewPage> createState() => _InvoicePreviewPageState();
}

class _InvoicePreviewPageState extends State<InvoicePreviewPage> {
  Uint8List? _pdfBytes;

  bool _isLoading = true;

  String? _errorMessage;

  String get _fileName {
    final number = widget.invoiceNumber;

    if (number == null || number.trim().isEmpty) {
      return 'MotoTrack-Invoice-${widget.serviceOrderId}.pdf';
    }

    final safeNumber = number.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '-');

    return '$safeNumber.pdf';
  }

  @override
  void initState() {
    super.initState();

    _loadInvoice();
  }

  Future<void> _loadInvoice() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final bytes = await PaymentService.downloadInvoice(widget.serviceOrderId);

      if (!mounted) return;

      setState(() {
        _pdfBytes = bytes;
      });
    } on ApiException catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Unable to load invoice PDF.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,

      appBar: AppBar(title: const Text('Service Invoice')),

      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_pdfBytes == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.screenPadding),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              const Icon(
                Icons.picture_as_pdf_outlined,
                color: AppColors.textSecondary,
                size: 52,
              ),

              const SizedBox(height: AppConstants.spacingMd),

              Text(
                _errorMessage ?? 'Unable to load invoice.',

                textAlign: TextAlign.center,

                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppConstants.fontSm,
                ),
              ),

              const SizedBox(height: AppConstants.spacingLg),

              ElevatedButton(
                onPressed: _loadInvoice,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    return PdfPreview(
      build: (_) async => _pdfBytes!,

      pdfFileName: _fileName,

      canChangeOrientation: false,
      canChangePageFormat: false,
      canDebug: false,

      allowPrinting: true,
      allowSharing: true,

      maxPageWidth: 700,
    );
  }
}
