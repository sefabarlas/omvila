import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/appointments/data/appointment_repository.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "Ara" / "SMS": numara yanıtta varsa (customer.phone.view) doğrudan; yoksa
/// manageRevealCustomerPhone ile arama anında açılır. Numara gösterilmez.
Future<void> contactCustomer(
  BuildContext context,
  WidgetRef ref,
  AppointmentDetailCustomer customer,
  PhoneRevealRequestPurposeEnum purpose,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final launcher = ref.read(externalLauncherProvider);
  try {
    final phone =
        customer.phone ??
        await ref
            .read(appointmentActionsProvider)
            .revealPhone(customer.brandCustomerId, purpose);
    final scheme = purpose == PhoneRevealRequestPurposeEnum.sms ? 'sms' : 'tel';
    final opened = await launcher.open(Uri(scheme: scheme, path: phone));
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Bu cihazda arama açılamadı.')),
      );
    }
  } on ApiProblem catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
  }
}
