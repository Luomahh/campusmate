// lib/core/utils/batch_config.dart
//
// All dates for the batch this app is built for, in ONE place.
// Values are Nigerian wall-clock time (hence DateTime.utc, no device tz).
// Later you can load these from Firestore/Supabase so each batch gets its own.
class BatchConfig {
  const BatchConfig({
    required this.label,
    required this.start,
    required this.closing,
    required this.popDate,
    required this.popConfirmed,
  });

  final String label;

  /// First day of orientation camp (Wed 4 Nov 2026).
  final DateTime start;

  /// Closing ceremony / collection of corps members, i.e. leaving camp (Tue 24 Nov 2026).
  final DateTime closing;

  /// Passing Out Parade = END of the service year, when certificates are issued.
  /// NYSC has not announced this for 2026 Batch C Stream II, so this is an
  /// ESTIMATE (about a year after camp). Update it and set popConfirmed: true
  /// as soon as NYSC publishes the date.
  final DateTime popDate;
  final bool popConfirmed;

  static final current = BatchConfig(
    label: '2026 Batch C · Stream II',
    start: DateTime.utc(2026, 11, 4),
    closing: DateTime.utc(2026, 11, 24, 10, 0),
    popDate: DateTime.utc(2027, 11, 25, 9, 0),
    popConfirmed: false,
  );
}