// Imports Flutter's ready-made building blocks
import 'package:material_ui/material_ui.dart';

// Under 600 pixels counts as a phone
// Shared widgets use this to switch to smaller sizes
bool isCompact(BuildContext context) => MediaQuery.sizeOf(context).width < 600;