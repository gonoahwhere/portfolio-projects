// Gives access to Random, used to make the ID
import 'dart:math';

// Makes a new ID from the current time plus a random number
// The time keeps IDs different over time, the random part keeps two things
// made at the same moment different, this is a shared helper used in multiple files
String newId() {
    final time = DateTime.now().microsecondsSinceEpoch;
    final random = Random().nextInt(1 << 32);
    return '$time-$random';
}