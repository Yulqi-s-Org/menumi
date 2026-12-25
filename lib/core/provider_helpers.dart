import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Mengambil provider secara aman tanpa crash jika widget di-mount terpisah
/// (mis. pada widget test standalone).
T? maybeWatch<T>(BuildContext context) {
  try {
    return Provider.of<T>(context, listen: true);
  } on ProviderNotFoundException {
    return null;
  }
}

/// Membaca provider secara aman tanpa rebuild dan tanpa crash jika tidak ada di tree.
T? maybeRead<T>(BuildContext context) {
  try {
    return Provider.of<T>(context, listen: false);
  } on ProviderNotFoundException {
    return null;
  }
}
