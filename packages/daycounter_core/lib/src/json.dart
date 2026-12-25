/// Returns [json] as an object with `version: 1`, or throws.
Map<String, Object?> readObject(Object? json) {
  if (json is! Map<String, Object?>) {
    throw const FormatException('Expected a JSON object');
  }
  if (json['version'] != 1) {
    throw FormatException('Unsupported version: ${json['version']}');
  }
  return json;
}

T read<T>(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! T) throw FormatException('Missing or invalid "$key"');
  return value;
}

/// Runs a model constructor, reporting rejected values as bad input.
T decode<T>(T Function() build) {
  try {
    return build();
  } on ArgumentError catch (error) {
    throw FormatException('Invalid value: $error');
  }
}
