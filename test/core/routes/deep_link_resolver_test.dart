import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/routes/deep_link_resolver.dart';
import 'package:mal3abk/core/routes/routes.dart';

void main() {
  test('resolves support ticket notification deep links', () {
    final target = DeepLinkResolver.resolve(
      'malabak://support/tickets/5bd8f1c8-0a25-4e8f-9f9b-48c4a5a4c2f4',
    );

    expect(target?.route, AppRoutes.supportTicketThread);
    expect(target?.arguments, '5bd8f1c8-0a25-4e8f-9f9b-48c4a5a4c2f4');
  });
}
