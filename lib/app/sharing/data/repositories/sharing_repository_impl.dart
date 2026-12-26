import 'package:injectable/injectable.dart';
import 'package:share_plus/share_plus.dart';

import '/app/sharing/domain/repositories/sharing_repository.dart';
import '/app/sharing/domain/store_link.dart';
import '/core/diagnostics/diagnostics.dart';

@LazySingleton(as: SharingRepository)
class SharingRepositoryImpl implements SharingRepository {
  @override
  Future<void> share(String text) async {
    try {
      await SharePlus.instance.share(ShareParams(text: '$text\n${StoreLink.url}'));
    } catch (e) {
      // nothing to do when the phone has no share sheet
      Diagnostics.log('sharing', 'share: $e');
    }
  }
}
