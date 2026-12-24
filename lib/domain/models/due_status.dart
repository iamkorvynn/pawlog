/// Urgency status for a scheduled care task or vet/vaccine due date.
enum DueStatus {
  overdue,
  dueToday,
  upcoming,
  none;

  String get label {
    switch (this) {
      case DueStatus.overdue:
        return 'Overdue';
      case DueStatus.dueToday:
        return 'Due today';
      case DueStatus.upcoming:
        return 'Upcoming';
      case DueStatus.none:
        return 'Unscheduled';
    }
  }

  int get sortRank {
    switch (this) {
      case DueStatus.overdue:
        return 0;
      case DueStatus.dueToday:
        return 1;
      case DueStatus.upcoming:
        return 2;
      case DueStatus.none:
        return 3;
    }
  }

  bool get isActionable => this == DueStatus.overdue || this == DueStatus.dueToday;
}
