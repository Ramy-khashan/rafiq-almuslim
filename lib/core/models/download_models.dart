enum PackStatus { idle, running, done, error }

/// Immutable progress snapshot for a downloadable content pack.
class PackProgress {
  final PackStatus status;
  final int done;
  final int total;
  final String? message;

  const PackProgress({
    this.status = PackStatus.idle,
    this.done = 0,
    this.total = 0,
    this.message,
  });

  const PackProgress.done([int total = 0])
    : status = PackStatus.done,
      done = total,
      total = total,
      message = null;

  bool get isRunning => status == PackStatus.running;
  bool get isDone => status == PackStatus.done;
  bool get isError => status == PackStatus.error;

  /// 0..1, or null when the total is not known yet.
  double? get fraction => total <= 0 ? null : (done / total).clamp(0.0, 1.0);

  PackProgress copyWith({
    PackStatus? status,
    int? done,
    int? total,
    String? message,
  }) => PackProgress(
    status: status ?? this.status,
    done: done ?? this.done,
    total: total ?? this.total,
    message: message ?? this.message,
  );
}

/// Thrown internally to stop a pack download when the user cancels it.
class DownloadCancelled implements Exception {
  const DownloadCancelled();
  @override
  String toString() => 'cancelled';
}
