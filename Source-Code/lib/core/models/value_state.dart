/// A value that is either known, not recorded/not chosen (unknown), or could not
/// be obtained from its source (unavailable).
///
/// Unknown and unavailable are never treated as "no", "safe", "authorised" or
/// "present" anywhere in the app.
sealed class ValueState<T> {
  const ValueState();

  bool get isKnown => this is Known<T>;
}

final class Known<T> extends ValueState<T> {
  const Known(this.value);

  final T value;
}

final class Unknown<T> extends ValueState<T> {
  const Unknown(this.reason);

  final String reason;
}

final class Unavailable<T> extends ValueState<T> {
  const Unavailable(this.reason);

  final String reason;
}
