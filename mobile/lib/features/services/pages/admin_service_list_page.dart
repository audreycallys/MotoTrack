import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';
import '../../customer/widgets/customer_page_header.dart';

import '../models/service_model.dart';
import '../services/service_service.dart';

import '../widgets/master_service_card.dart';
import '../widgets/service_catalog_overview.dart';
import '../widgets/service_catalog_empty_state.dart';

import 'service_form_page.dart';

class AdminServiceListPage extends StatefulWidget {
  final bool isActive;

  const AdminServiceListPage({super.key, this.isActive = true});

  @override
  State<AdminServiceListPage> createState() => _AdminServiceListPageState();
}

class _AdminServiceListPageState extends State<AdminServiceListPage> {
  final _searchController = TextEditingController();

  List<ServiceModel> _services = [];

  bool _isLoading = true;
  bool _isLoadingRequest = false;
  bool _isOpeningForm = false;
  bool _isDeleting = false;
  bool _hasLoaded = false;

  String _searchQuery = '';
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    if (widget.isActive) {
      _loadServices();
    }
  }

  @override
  void didUpdateWidget(covariant AdminServiceListPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isActive && !oldWidget.isActive) {
      _loadServices();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ========================================
  // LOAD SERVICES
  // ========================================

  Future<void> _loadServices() async {
    if (_isLoadingRequest) return;

    setState(() {
      _isLoadingRequest = true;
      _isLoading = !_hasLoaded;
      _errorMessage = null;
    });

    try {
      final services = await ServiceService.getServices();

      if (!mounted) return;

      setState(() {
        _services = services;
        _hasLoaded = true;
      });
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleSessionExpired();
        return;
      }

      _handleLoadError(error.message);
    } catch (error) {
      if (!mounted) return;

      _handleLoadError('Failed to load services. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoadingRequest = false;
        });
      }
    }
  }

  // ========================================
  // SEARCH
  // ========================================

  List<ServiceModel> get _filteredServices {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) return _services;

    return _services.where((service) {
      return service.name.toLowerCase().contains(query) ||
          service.code.toLowerCase().contains(query) ||
          (service.description ?? '').toLowerCase().contains(query);
    }).toList();
  }

  int get _servicesWithReminder {
    return _services.where((service) => service.hasReminder).length;
  }

  // ========================================
  // ADD & EDIT SERVICE
  // ========================================

  Future<void> _openServiceForm({ServiceModel? service}) async {
    if (_isOpeningForm || _isDeleting) return;

    setState(() {
      _isOpeningForm = true;
    });

    try {
      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => ServiceFormPage(service: service)),
      );

      if (!mounted) return;

      if (result == true) {
        _searchController.clear();

        setState(() {
          _searchQuery = '';
        });

        await _loadServices();

        if (!mounted) return;

        _showMessage(
          service == null
              ? 'Service created successfully'
              : 'Service updated successfully',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningForm = false;
        });
      }
    }
  }

  // ========================================
  // DELETE CONFIRMATION
  // ========================================

  Future<void> _confirmDelete(ServiceModel service) async {
    if (_isDeleting || _isOpeningForm) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          surfaceTintColor: Colors.transparent,

          title: const Text(
            'Delete Service?',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontLg,
              fontWeight: FontWeight.w600,
            ),
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                'Are you sure you want to delete '
                '${service.name}?',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppConstants.fontMd,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: AppConstants.spacingMd),

              Container(
                padding: const EdgeInsets.all(AppConstants.spacingSmd),

                decoration: BoxDecoration(
                  color: AppColors.softSurface,
                  borderRadius: BorderRadius.circular(AppConstants.smallRadius),
                ),

                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),

                    SizedBox(width: AppConstants.spacingSm),

                    Expanded(
                      child: Text(
                        'This service will no longer be '
                        'available in the active service catalog.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppConstants.fontSm,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.white,
                minimumSize: const Size(0, 44),
              ),

              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (confirmed == true) {
      await _deleteService(service);
    }
  }

  Future<void> _deleteService(ServiceModel service) async {
    if (_isDeleting) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      await ServiceService.deleteService(service.id);

      if (!mounted) return;

      setState(() {
        _services.removeWhere((item) => item.id == service.id);
      });

      await _loadServices();

      if (!mounted) return;

      _showMessage('Service deleted successfully');
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleSessionExpired();
        return;
      }

      _showMessage(error.message, isError: true);
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        'Failed to delete service. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  // ========================================
  // ERROR & AUTHENTICATION
  // ========================================

  void _handleLoadError(String message) {
    if (!_hasLoaded) {
      setState(() {
        _errorMessage = message;
      });

      return;
    }

    _showMessage(message, isError: true);
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? AppColors.error : AppColors.success,

        content: Text(message),
      ),
    );
  }

  Future<void> _handleSessionExpired() async {
    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  // ========================================
  // BUILD PAGE
  // ========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          CustomerPageHeader(
            eyebrow: 'SERVICE CATALOG',
            title: 'Services',
            subtitle: 'Manage workshop services and pricing.',
            actionLabel: 'Add Service',
            onAction: () => _openServiceForm(),
          ),

          if (_isLoadingRequest || _isDeleting)
            const LinearProgressIndicator(
              minHeight: 2,
              color: AppColors.primary,
              backgroundColor: AppColors.primarySoft,
            ),

          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_errorMessage != null) {
      return _buildErrorState();
    }

    final services = _filteredServices;

    return RefreshIndicator(
      onRefresh: _loadServices,
      color: AppColors.primary,

      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),

            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.screenPadding,
                AppConstants.pageContentTopSpacing,
                AppConstants.screenPadding,
                AppConstants.sectionSpacing,
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,

                children: [
                  ServiceCatalogOverview(
                    totalServices: _services.length,
                    servicesWithReminder: _servicesWithReminder,
                  ),

                  const SizedBox(height: AppConstants.sectionSpacing),

                  _buildSearchField(),

                  const SizedBox(height: AppConstants.sectionSpacing),

                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Service Catalog',

                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: AppConstants.fontLg,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),

                      Text(
                        '${services.length} ${services.length == 1 ? 'service' : 'services'}',

                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppConstants.fontSm,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppConstants.spacingMd),

                  if (services.isEmpty)
                    ServiceCatalogEmptyState(
                      isSearching: _searchQuery.trim().isNotEmpty,

                      onAdd: () => _openServiceForm(),
                    )
                  else
                    ...services.map(
                      (service) => Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppConstants.spacingMd,
                        ),

                        child: MasterServiceCard(
                          service: service,

                          onEdit: () => _openServiceForm(service: service),

                          onDelete: () => _confirmDelete(service),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ========================================
  // SEARCH FIELD
  // ========================================

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,

      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },

      decoration: InputDecoration(
        hintText: 'Search services...',

        filled: true,
        fillColor: AppColors.white,

        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.textSecondary,
        ),

        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();

                  setState(() {
                    _searchQuery = '';
                  });
                },

                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textSecondary,
                ),
              )
            : null,

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.inputRadius),

          borderSide: const BorderSide(color: AppColors.subtleBorder),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.inputRadius),

          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }

  // ========================================
  // ERROR STATE
  // ========================================

  Widget _buildErrorState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),

        child: Column(
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              color: AppColors.error,
              size: 52,
            ),

            const SizedBox(height: AppConstants.spacingMd),

            const Text(
              'Unable to Load Services',

              textAlign: TextAlign.center,

              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppConstants.fontLg,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: AppConstants.spacingSm),

            Text(
              _errorMessage ?? 'Something went wrong.',

              textAlign: TextAlign.center,

              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
              ),
            ),

            const SizedBox(height: AppConstants.spacingLg),

            ElevatedButton.icon(
              onPressed: _loadServices,

              icon: const Icon(Icons.refresh_rounded),

              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
