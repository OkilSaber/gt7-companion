// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'GT7 Companion';

  @override
  String get navPitBoard => 'Pit board';

  @override
  String get navUsed => 'Used';

  @override
  String get navLegend => 'Legend';

  @override
  String get navGarage => 'Garage';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get pitBoardTitle => 'Buy today';

  @override
  String pitBoardLeavingSoon(int count) {
    return 'Leaving within 48h · $count';
  }

  @override
  String pitBoardTotal(String amount) {
    return 'Σ $amount';
  }

  @override
  String pitBoardTotalSemantics(String amount) {
    return 'Total $amount credits';
  }

  @override
  String get pitBoardNothingSoon => 'Nothing leaves in the next 48 hours';

  @override
  String get pitBoardNextDepartures => 'Next departures';

  @override
  String get pitBoardAllCaughtUp => 'All caught up';

  @override
  String get pitBoardAllCaughtUpBody =>
      'You own every car currently for sale at the dealers.';

  @override
  String get sectionUsed => 'Used';

  @override
  String get sectionLegend => 'Legend';

  @override
  String get usedTitle => 'Used cars';

  @override
  String get legendTitle => 'Legend cars';

  @override
  String updatedOn(String date) {
    return 'Updated $date';
  }

  @override
  String get offline => 'Offline';

  @override
  String carsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cars',
      one: '1 car',
      zero: 'No cars',
    );
    return '$_temp0';
  }

  @override
  String get filterAll => 'All';

  @override
  String get filterNotOwned => 'Not owned';

  @override
  String get filterAvailable => 'In stock';

  @override
  String get filterNew => 'New';

  @override
  String get filterOwned => 'Owned';

  @override
  String get filterLimited => 'Limited';

  @override
  String get filterSoldOut => 'Sold out';

  @override
  String get stateNormal => 'in stock';

  @override
  String get stateLimited => 'limited stock';

  @override
  String get stateSoldOut => 'sold out';

  @override
  String get stateNew => 'new';

  @override
  String get stockNormal => 'In stock';

  @override
  String get stockLimited => 'Limited';

  @override
  String get stockSoldOut => 'Sold out';

  @override
  String get owned => 'Owned';

  @override
  String get soldOutChip => 'Sold';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count d',
      zero: 'Last day',
    );
    return '$_temp0';
  }

  @override
  String daysShortRange(int min, int max) {
    return '$min–$max d';
  }

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'Last day',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Last day';

  @override
  String get price => 'Price';

  @override
  String get departure => 'Departure';

  @override
  String get stock => 'Stock';

  @override
  String get engineSwap => 'Engine swap';

  @override
  String get reward => 'Reward';

  @override
  String rewardMenuBook(String number) {
    return 'Menu Book $number';
  }

  @override
  String rewardMission(String name) {
    return 'Mission: $name';
  }

  @override
  String get medalGold => 'gold';

  @override
  String get medalSilver => 'silver';

  @override
  String get medalBronze => 'bronze';

  @override
  String get lottery => 'Lottery';

  @override
  String lotteryTicket(String size) {
    return 'Ticket $size';
  }

  @override
  String get markOwned => 'Mark as owned';

  @override
  String get ownedRemove => 'Owned — remove';

  @override
  String markOwnedTooltip(String name) {
    return 'Mark $name as owned';
  }

  @override
  String unmarkOwnedTooltip(String name) {
    return 'Remove $name from owned cars';
  }

  @override
  String creditsAmount(String amount) {
    return '$amount Cr';
  }

  @override
  String get garageTitle => 'Garage';

  @override
  String get completion => 'complete';

  @override
  String get ownedLabel => 'Owned';

  @override
  String ownedOfTotal(String owned, String total) {
    return '$owned / $total';
  }

  @override
  String ownedOfTotalSemantics(int owned, int total, int percent) {
    return '$owned of $total cars owned, $percent percent';
  }

  @override
  String remainingCars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cars to go',
      one: '1 car to go',
      zero: 'Collection complete',
    );
    return '$_temp0';
  }

  @override
  String get byRegion => 'By region';

  @override
  String get searchLabel => 'Car or brand';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get regionAll => 'All';

  @override
  String get regionOther => 'Other';

  @override
  String get ownedOnly => 'Owned only';

  @override
  String get sortBy => 'Sort';

  @override
  String get sortName => 'Name';

  @override
  String get sortBrand => 'Brand';

  @override
  String get sortCountry => 'Country';

  @override
  String get noCarsMatch => 'No cars match these filters';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get dealerLoadError => 'Couldn\'t load dealer data.';

  @override
  String get carListLoadError => 'Couldn\'t load the car list.';

  @override
  String get pullToRetry => 'Pull down to try again.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get notificationsSection => 'Notifications';

  @override
  String get notificationsDescription =>
      'Alert me when a car I don\'t own arrives at a dealer (checked in the background about every 12 hours).';

  @override
  String get notifUsed => 'Used car dealer';

  @override
  String get notifLegend => 'Legend dealer';

  @override
  String get languageSection => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get dataSection => 'Data';

  @override
  String get lastUpdated => 'Last updated';

  @override
  String get never => 'Never';

  @override
  String get catalogSize => 'Cars in catalog';

  @override
  String get ownedCars => 'Cars owned';

  @override
  String get refreshDealer => 'Refresh dealer data';

  @override
  String get refreshAll => 'Refresh all data';

  @override
  String get aboutSection => 'About';

  @override
  String madeBy(String name) {
    return 'Made by $name';
  }

  @override
  String get githubProfile => 'OkilSaber on GitHub';

  @override
  String get dataSource => 'Dealer data by ddm999/gt7info';

  @override
  String get dataSourceNote =>
      'Not affiliated with Polyphony Digital or Sony Interactive Entertainment.';

  @override
  String get licenses => 'Open-source licenses';

  @override
  String get linkOpenError => 'Couldn\'t open the link.';

  @override
  String get notifChannelName => 'Car alerts';

  @override
  String get notifChannelDescription => 'New cars at the GT7 dealers';

  @override
  String get notifSingleTitle => 'New at the dealer';

  @override
  String notifSingleBody(String name, String price) {
    return '$name is available for $price Cr.';
  }

  @override
  String notifSingleBodyLimited(String name, String price) {
    return '$name is available in limited stock for $price Cr.';
  }

  @override
  String notifSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new cars at the dealers',
      one: '1 new car at the dealers',
    );
    return '$_temp0';
  }
}
