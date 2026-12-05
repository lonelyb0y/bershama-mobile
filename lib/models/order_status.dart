/// Figma status chips. Status includes text, never color alone.
enum OrderStatus {
  confirmed('Confirmed'),
  picking('Picking'),
  inTransit('In transit'),
  delivered('Delivered'),
  exception('Exception'),
  pending('Pending');

  const OrderStatus(this.label);
  final String label;
}

/// Phase 1 §2.3 order lifecycle: Submitted → Prepared → Dispatched →
/// Delivered or Problem Reported.
enum OrderLifecycle {
  submitted('Submitted'),
  prepared('Prepared'),
  dispatched('Dispatched'),
  delivered('Delivered'),
  problemReported(problemReportedLabel);

  const OrderLifecycle(this.label);
  final String label;
}

/// Terminal non-success outcome (P1: `Problem Reported`).
const String problemReportedLabel = 'Problem Reported';
