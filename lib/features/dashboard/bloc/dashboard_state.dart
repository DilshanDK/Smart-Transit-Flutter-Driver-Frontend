import '../../../core/models/driver_models.dart';

class DashboardState {
  final DriverProfile? profile;
  final Map<String, dynamic>? routeDetails;
  final Map<String, dynamic>? dailySummary;
  final bool isLoading;
  final bool isShiftToggling;
  final bool isTapProcessing;
  final String? error;
  final String? tapError;
  final Map<String, dynamic>? tapResult;

  const DashboardState({
    this.profile,
    this.routeDetails,
    this.dailySummary,
    this.isLoading = false,
    this.isShiftToggling = false,
    this.isTapProcessing = false,
    this.error,
    this.tapError,
    this.tapResult,
  });

  DashboardState copyWith({
    DriverProfile? profile,
    Map<String, dynamic>? routeDetails,
    Map<String, dynamic>? dailySummary,
    bool? isLoading,
    bool? isShiftToggling,
    bool? isTapProcessing,
    String? error,
    String? tapError,
    Map<String, dynamic>? tapResult,
    bool clearError = false,
    bool clearTapError = false,
    bool clearTapResult = false,
  }) {
    return DashboardState(
      profile: profile ?? this.profile,
      routeDetails: routeDetails ?? this.routeDetails,
      dailySummary: dailySummary ?? this.dailySummary,
      isLoading: isLoading ?? this.isLoading,
      isShiftToggling: isShiftToggling ?? this.isShiftToggling,
      isTapProcessing: isTapProcessing ?? this.isTapProcessing,
      error: clearError ? null : (error ?? this.error),
      tapError: clearTapError ? null : (tapError ?? this.tapError),
      tapResult: clearTapResult ? null : (tapResult ?? this.tapResult),
    );
  }
}
