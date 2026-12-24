import '../models/vet_visit.dart';
import 'date_utils.dart';

/// Pure veterinary appointment planning, sorting, and checklist helpers.
abstract final class VetPlanner {
  /// Returns appointments scheduled for today or later relative to [now],
  /// sorted soonest first (then by [VetAppointmentRecord.id]).
  static List<VetAppointmentRecord> upcomingAppointments(
    List<VetAppointmentRecord> appointments,
    DateTime now,
  ) {
    final result = [
      for (final appointment in appointments)
        if (appointment.isUpcomingOn(now)) appointment,
    ];
    result.sort((a, b) {
      final cmp = a.scheduledAt.compareTo(b.scheduledAt);
      if (cmp != 0) return cmp;
      return a.id.compareTo(b.id);
    });
    return result;
  }

  /// Returns appointments still marked [AppointmentStatus.scheduled] whose
  /// calendar date is strictly before [now], sorted oldest first (then by
  /// [VetAppointmentRecord.id]).
  static List<VetAppointmentRecord> overdueAppointments(
    List<VetAppointmentRecord> appointments,
    DateTime now,
  ) {
    final result = [
      for (final appointment in appointments)
        if (appointment.status == AppointmentStatus.scheduled &&
            daysUntil(appointment, now) < 0)
          appointment,
    ];
    result.sort((a, b) {
      final cmp = a.scheduledAt.compareTo(b.scheduledAt);
      if (cmp != 0) return cmp;
      return a.id.compareTo(b.id);
    });
    return result;
  }

  /// Returns the soonest upcoming appointment relative to [now], or `null` when
  /// none are upcoming.
  static VetAppointmentRecord? nextAppointment(
    List<VetAppointmentRecord> appointments,
    DateTime now,
  ) {
    final upcoming = upcomingAppointments(appointments, now);
    if (upcoming.isEmpty) return null;
    return upcoming.first;
  }

  /// Suggests the next calendar date for [visitType] after [lastVisit]
  /// (DST-safe), or `null` when [visitType.defaultIntervalDays] is `0`.
  static DateTime? suggestedNextCheckup({
    required DateTime lastVisit,
    required VetVisitType visitType,
  }) {
    final intervalDays = visitType.defaultIntervalDays;
    if (intervalDays <= 0) return null;
    return PawDateUtils.addDays(lastVisit, intervalDays);
  }

  /// Calendar-day delta from [now] to [appointment.scheduledAt].
  ///
  /// Negative values mean past/overdue, `0` means today, and positive values
  /// mean days remaining.
  static int daysUntil(VetAppointmentRecord appointment, DateTime now) {
    return PawDateUtils.daysBetween(now, appointment.scheduledAt);
  }

  /// Returns a practical, non-medical preparation checklist for [visitType].
  static List<String> preparationChecklist(VetVisitType visitType) {
    switch (visitType) {
      case VetVisitType.checkup:
        return const [
          'Bring vaccination records and microchip number',
          'Pack a list of current food and medications',
          'Write down any questions or changes you noticed',
          'Secure carrier or leash and bring a payment method',
        ];
      case VetVisitType.vaccination:
        return const [
          'Bring previous vaccination certificate',
          'Confirm pet ID and microchip details',
          'Note any past vet-documented sensitivities',
          'Bring a carrier or leash for the waiting room',
        ];
      case VetVisitType.dental:
        return const [
          'Confirm clinic pre-visit instructions before arrival',
          'Bring any prior dental records or charts',
          'Share a list of current medications with the desk',
          'Bring a carrier or leash and emergency contact number',
        ];
      case VetVisitType.surgery:
        return const [
          'Confirm drop-off time and clinic pre-visit instructions',
          'Bring signed consent paperwork if provided ahead of time',
          'Leave an up-to-date emergency contact phone number',
          'Prepare a carrier or clean blanket for the ride home',
        ];
      case VetVisitType.emergency:
        return const [
          'Call ahead to confirm the clinic is ready for arrival',
          'Bring pet ID, microchip details, and payment method',
          'Bring a list of current medications and key dates',
          'Use a secure carrier or leash for safe transport',
        ];
      case VetVisitType.followUp:
        return const [
          'Bring discharge paperwork from the previous visit',
          'Write down questions or updates to share at check-in',
          'Pack any records or items the clinic asked you to return',
          'Secure carrier or leash before leaving home',
        ];
      case VetVisitType.labWork:
        return const [
          'Confirm sample or arrival instructions with the clinic',
          'Bring copies of any previous lab reports if new to the clinic',
          'Note current medications and supplements on a short list',
          'Bring a carrier or leash and payment method',
        ];
      case VetVisitType.other:
        return const [
          'Bring relevant records from earlier visits',
          'Pack a short list of questions for the appointment',
          'Confirm clinic address, parking, and check-in time',
          'Bring a carrier or leash and payment method',
        ];
    }
  }

  /// Returns whether [appointment] is a completed follow-up visit.
  ///
  /// Checking whether a newer future appointment already exists is left to the
  /// caller.
  static bool needsFollowUp({
    required VetAppointmentRecord appointment,
    required DateTime now,
  }) {
    return appointment.status == AppointmentStatus.completed &&
        appointment.visitType == VetVisitType.followUp;
  }
}
