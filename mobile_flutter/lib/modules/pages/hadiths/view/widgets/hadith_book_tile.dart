import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../../config/routing/app_router_keys.dart';
import '../../../../../core/components/list_entry_card.dart';
import '../../../../../core/models/hadith_models.dart';
import '../../../../../core/models/route_args.dart';
import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import 'book_download_button.dart';

/// One hadith book: name, number of hadiths and its download control.
class HadithBookTile extends StatelessWidget {
  const HadithBookTile({super.key, required this.index, required this.book});

  final int index;
  final HadithsModel book;

  @override
  Widget build(BuildContext context) {
    return ListEntryCard(
      index: index,
      icon: FontAwesomeIcons.book,
      title: book.name,
      subtitle: '${convertToArabic(book.total.toString())} حديث',
      trailing: BookDownloadButton(slug: book.slug, name: book.name),
      onTap: () => RouterHandler.navigate(
        context,
        AppRouterKeys.hadithDetails,
        extra: HadithDetailsArgs(name: book.name, slug: book.slug),
      ),
    );
  }
}
