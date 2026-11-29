import '../models/conservation_cause_model.dart';

/// Payment processing must be connected before accepting contributions.
class ConservationService {
  static const List<ConservationCauseModel> activeCauses = [];

  Future<ConservationDonationModel> processContribution({
    required String causeId,
    required String causeTitle,
    required String locationName,
    required String userId,
    required String donorName,
    required String schoolOrNote,
    required int amountLkr,
    required String paymentMethod,
    String? payHerePaymentId,
  }) async {
    throw UnsupportedError('Contributions are not available yet.');
  }
}
