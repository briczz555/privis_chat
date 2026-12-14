import '../network/exceptions/network_exception.dart';

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String formatDateTime(DateTime? value) {
  if (value == null) {
    return '-';
  }

  final local = value.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');

  return '$day ${_months[local.month - 1]} ${local.year} $hour:$minute';
}

String messageFromError(Object error) {
  if (error is NetworkException) {
    return error.message;
  }
  return 'Terjadi kesalahan tak terduga.';
}
