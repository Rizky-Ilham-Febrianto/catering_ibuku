import 'package:url_launcher/url_launcher.dart';

String formatWa(String no) {
  var n = no.replaceAll(RegExp(r'[^0-9+]'), '');
  if (n.startsWith('+')) n = n.substring(1);
  if (n.startsWith('0')) {
    n = '62${n.substring(1)}';
  } else if (n.startsWith('8')) {
    n = '62$n';
  }
  return n;
}

Future<bool> bukaWhatsApp(String no, String pesan) {
  final uri = Uri.parse(
    'https://wa.me/${formatWa(no)}?text=${Uri.encodeComponent(pesan)}',
  );
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}