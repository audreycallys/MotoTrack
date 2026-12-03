import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../vehicles/models/vehicle_model.dart';

import '../models/service_order_model.dart';
import '../services/service_order_service.dart';
import '../widgets/service_status_badge.dart';

class ServiceDetailPage extends StatefulWidget {
  final int orderId;
  final VehicleModel? vehicle;

  const ServiceDetailPage({super.key, required this.orderId, this.vehicle});

  @override
  State<ServiceDetailPage> createState() => _ServiceDetailPageState();
}

class _ServiceDetailPageState extends State<ServiceDetailPage> {
  ServiceOrderModel? _order;

  bool _isLoading = true;

  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final order = await ServiceOrderService.getServiceOrderById(
        widget.orderId,
      );

      if (!mounted) return;

      setState(() {
        _order = order;
      });
    } on ApiException catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Unable to load service details.';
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
      appBar: AppBar(title: Text('Service #${widget.orderId}')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_errorMessage != null || _order == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.screenPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _errorMessage ?? 'Unable to load service details.',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppConstants.spacingMd),

              ElevatedButton(
                onPressed: _loadDetail,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    final order = _order!;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadDetail,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSummary(order),

                const SizedBox(height: AppConstants.sectionSpacing),

                _buildSection(
                  title: 'Request Information',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildInformation(
                        'Submitted Date',
                        DateFormat(
                          'dd MMM yyyy, HH:mm',
                        ).format(order.createdAt.toLocal()),
                      ),

                      const SizedBox(height: AppConstants.spacingMd),

                      _buildInformation(
                        'Current Mileage',
                        order.mileage == null
                            ? 'Not provided'
                            : '${order.mileage} km',
                      ),

                      const SizedBox(height: AppConstants.spacingMd),

                      _buildInformation(
                        'Complaint / Service Notes',
                        order.complaint,
                      ),
                    ],
                  ),
                ),

                if (order.inspectionNotes != null) ...[
                  const SizedBox(height: AppConstants.sectionSpacing),

                  _buildSection(
                    title: 'Inspection Notes',
                    child: Text(
                      order.inspectionNotes!,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontSm,
                        height: 1.7,
                      ),
                    ),
                  ),
                ],

                if (order.estimatedCompletionAt != null) ...[
                  const SizedBox(height: AppConstants.sectionSpacing),

                  _buildSection(
                    title: 'Estimated Completion',
                    child: Text(
                      DateFormat(
                        'dd MMM yyyy, HH:mm',
                      ).format(order.estimatedCompletionAt!.toLocal()),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontMd,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],

                if (order.finalNotes != null) ...[
                  const SizedBox(height: AppConstants.sectionSpacing),

                  _buildSection(
                    title: 'Final Service Notes',
                    child: Text(
                      order.finalNotes!,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontSm,
                        height: 1.7,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummary(ServiceOrderModel order) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppConstants.iconRadius),
                ),
                child: const Icon(
                  Icons.build_rounded,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(width: AppConstants.spacingSmd),

              Expanded(
                child: Text(
                  'Service #${order.id}',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppConstants.fontXl,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              ServiceStatusBadge(order: order),
            ],
          ),

          const SizedBox(height: AppConstants.spacingMd),

          const Divider(color: AppColors.subtleBorder),

          const SizedBox(height: AppConstants.spacingMd),

          Row(
            children: [
              SizedBox(
                width: 100,
                height: 85,
                child: Image.asset(
                  AppConstants.motorcycleImage,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) {
                    return const Icon(
                      Icons.two_wheeler_rounded,
                      color: AppColors.dark,
                      size: 48,
                    );
                  },
                ),
              ),

              const SizedBox(width: AppConstants.spacingSmd),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.vehicle?.fullName ?? 'Vehicle #${order.vehicleId}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontLg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    if (widget.vehicle != null) ...[
                      const SizedBox(height: AppConstants.spacingXs),

                      Text(
                        widget.vehicle!.plateNumber,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppConstants.fontSm,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppConstants.fontLg,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: AppConstants.spacingSmd),

        Container(
          padding: const EdgeInsets.all(AppConstants.cardPadding),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          ),
          child: child,
        ),
      ],
    );
  }

  Widget _buildInformation(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontXs,
          ),
        ),

        const SizedBox(height: AppConstants.spacingXs),

        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppConstants.fontSm,
            fontWeight: FontWeight.w500,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}
