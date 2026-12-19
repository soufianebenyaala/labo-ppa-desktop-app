/// Lets the router ask the open form whether it may be left (unsaved
/// changes). The form page registers [confirmLeave] while it is shown.
final class FormExitGuard {
  Future<bool> Function()? _confirmLeave;

  void register(Future<bool> Function() confirmLeave) =>
      _confirmLeave = confirmLeave;

  void unregister(Future<bool> Function() confirmLeave) {
    if (identical(_confirmLeave, confirmLeave)) {
      _confirmLeave = null;
    }
  }

  /// `true` when there is no form, or the user accepts to leave it.
  Future<bool> mayLeave() async => await _confirmLeave?.call() ?? true;
}
