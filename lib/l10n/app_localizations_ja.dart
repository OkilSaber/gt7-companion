// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'GT7 Companion';

  @override
  String get navPitBoard => 'Pit board';

  @override
  String get navUsed => '中古車';

  @override
  String get navLegend => 'レジェンド';

  @override
  String get navGarage => 'ガレージ';

  @override
  String get settingsTooltip => '設定';

  @override
  String get pitBoardTitle => '今日の買い時';

  @override
  String pitBoardLeavingSoon(int count) {
    return '48時間以内に入れ替え · $count';
  }

  @override
  String pitBoardTotal(String amount) {
    return 'Σ $amount';
  }

  @override
  String pitBoardTotalSemantics(String amount) {
    return '合計 $amount クレジット';
  }

  @override
  String get pitBoardNothingSoon => '今後48時間で入れ替わる車はありません';

  @override
  String get pitBoardNextDepartures => '次の入れ替え';

  @override
  String get pitBoardAllCaughtUp => 'すべて入手済み';

  @override
  String get pitBoardAllCaughtUpBody => '現在ディーラーで販売中の車はすべて所有しています。';

  @override
  String get sectionUsed => '中古車';

  @override
  String get sectionLegend => 'レジェンド';

  @override
  String get usedTitle => '中古車';

  @override
  String get legendTitle => 'レジェンドカー';

  @override
  String updatedOn(String date) {
    return '更新: $date';
  }

  @override
  String get offline => 'オフライン';

  @override
  String carsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count台',
      one: '1台',
      zero: '車なし',
    );
    return '$_temp0';
  }

  @override
  String get filterAll => 'すべて';

  @override
  String get filterNotOwned => '未所有';

  @override
  String get filterAvailable => '在庫あり';

  @override
  String get filterNew => '新着';

  @override
  String get filterOwned => '所有済み';

  @override
  String get filterLimited => '限定';

  @override
  String get filterSoldOut => '売り切れ';

  @override
  String get stateNormal => '在庫あり';

  @override
  String get stateLimited => '限定在庫';

  @override
  String get stateSoldOut => '売り切れ';

  @override
  String get stateNew => '新着';

  @override
  String get stockNormal => '在庫あり';

  @override
  String get stockLimited => '限定';

  @override
  String get stockSoldOut => '売り切れ';

  @override
  String get owned => '所有済み';

  @override
  String get soldOutChip => '売切';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
      zero: '最終日',
    );
    return '$_temp0';
  }

  @override
  String daysShortRange(int min, int max) {
    return '$min–$max日';
  }

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '残り$count日',
      one: '残り1日',
      zero: '最終日',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => '最終日';

  @override
  String get price => '価格';

  @override
  String get departure => '入れ替え';

  @override
  String get stock => '在庫';

  @override
  String get engineSwap => 'エンジンスワップ';

  @override
  String get reward => '報酬';

  @override
  String rewardMenuBook(String number) {
    return 'メニューブック $number';
  }

  @override
  String rewardMission(String name) {
    return 'ミッション: $name';
  }

  @override
  String get medalGold => '金';

  @override
  String get medalSilver => '銀';

  @override
  String get medalBronze => '銅';

  @override
  String get lottery => 'ルーレット';

  @override
  String lotteryTicket(String size) {
    return 'チケット $size';
  }

  @override
  String get markOwned => '所有済みにする';

  @override
  String get ownedRemove => '所有済み — 解除';

  @override
  String markOwnedTooltip(String name) {
    return '$name を所有済みにする';
  }

  @override
  String unmarkOwnedTooltip(String name) {
    return '$name を所有車から外す';
  }

  @override
  String creditsAmount(String amount) {
    return '$amount Cr.';
  }

  @override
  String get garageTitle => 'ガレージ';

  @override
  String get completion => '達成';

  @override
  String get ownedLabel => '所有済み';

  @override
  String ownedOfTotal(String owned, String total) {
    return '$owned / $total';
  }

  @override
  String ownedOfTotalSemantics(int owned, int total, int percent) {
    return '$total台中$owned台所有、$percentパーセント';
  }

  @override
  String remainingCars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと$count台',
      zero: 'コンプリート',
    );
    return '$_temp0';
  }

  @override
  String get byRegion => '地域別';

  @override
  String get searchLabel => '車名・メーカー';

  @override
  String get clearSearch => '検索をクリア';

  @override
  String get regionAll => 'すべて';

  @override
  String get regionOther => 'その他';

  @override
  String get ownedOnly => '所有済みのみ';

  @override
  String get sortBy => '並べ替え';

  @override
  String get sortName => '名前';

  @override
  String get sortBrand => 'メーカー';

  @override
  String get sortCountry => '国';

  @override
  String get noCarsMatch => '条件に一致する車がありません';

  @override
  String get clearFilters => 'フィルターをクリア';

  @override
  String get dealerLoadError => 'ディーラーのデータを読み込めませんでした。';

  @override
  String get carListLoadError => '車の一覧を読み込めませんでした。';

  @override
  String get pullToRetry => '下に引いて再試行してください。';

  @override
  String get settingsTitle => '設定';

  @override
  String get notificationsSection => '通知';

  @override
  String get notificationsDescription =>
      '未所有の車がディーラーに入荷したらお知らせします(バックグラウンドで約12時間ごとに確認)。';

  @override
  String get notifUsed => '中古車ディーラー';

  @override
  String get notifLegend => 'レジェンドカーディーラー';

  @override
  String get languageSection => '言語';

  @override
  String get languageSystem => 'システムの言語';

  @override
  String get dataSection => 'データ';

  @override
  String get lastUpdated => '最終更新';

  @override
  String get never => 'なし';

  @override
  String get catalogSize => '収録車数';

  @override
  String get ownedCars => '所有車数';

  @override
  String get refreshDealer => 'ディーラーデータを更新';

  @override
  String get refreshAll => 'すべて更新';

  @override
  String get aboutSection => 'アプリについて';

  @override
  String madeBy(String name) {
    return '制作: $name';
  }

  @override
  String get githubProfile => 'GitHubのOkilSaber';

  @override
  String get dataSource => 'ディーラーデータ提供: ddm999/gt7info';

  @override
  String get dataSourceNote =>
      'Polyphony Digital および Sony Interactive Entertainment とは無関係です。';

  @override
  String get licenses => 'オープンソースライセンス';

  @override
  String get linkOpenError => 'リンクを開けませんでした。';

  @override
  String get notifChannelName => '車の通知';

  @override
  String get notifChannelDescription => 'GT7ディーラーの新着車';

  @override
  String get notifSingleTitle => 'ディーラーに新着';

  @override
  String notifSingleBody(String name, String price) {
    return '$name が $price Cr. で入荷しました。';
  }

  @override
  String notifSingleBodyLimited(String name, String price) {
    return '$name が限定在庫で $price Cr. で入荷しました。';
  }

  @override
  String notifSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ディーラーに新着車 $count台',
    );
    return '$_temp0';
  }
}
