import 'package:uuid/uuid.dart';

const Uuid _uuid = Uuid();

/// A new random (UUID v4) id.
///
/// Ids are generated on the device rather than by the server, so rows can be
/// created offline and synced later without ever colliding.
String newId() => _uuid.v4();
