import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('pt')
  ];

  /// Application name, shown in the task switcher and notifications.
  ///
  /// In en, this message translates to:
  /// **'GT7 Companion'**
  String get appTitle;

  /// Name of the home tab. Keep 'Pit board' untranslated in every language (it is a product term).
  ///
  /// In en, this message translates to:
  /// **'Pit board'**
  String get navPitBoard;

  /// Bottom navigation label for the used car dealer tab. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get navUsed;

  /// Bottom navigation label for the legend car dealer tab. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get navLegend;

  /// Bottom navigation label for the user's car collection tab. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Garage'**
  String get navGarage;

  /// Tooltip / accessibility label of the gear icon that opens the settings screen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// Large heading of the Pit board home screen: the cars worth buying now before they leave the dealer.
  ///
  /// In en, this message translates to:
  /// **'Buy today'**
  String get pitBoardTitle;

  /// Section header above the list of cars that leave the dealer within 48 hours, with the number of cars.
  ///
  /// In en, this message translates to:
  /// **'Leaving within 48h · {count}'**
  String pitBoardLeavingSoon(int count);

  /// Total price of all cars leaving within 48 hours. The amount is already formatted.
  ///
  /// In en, this message translates to:
  /// **'Σ {amount}'**
  String pitBoardTotal(String amount);

  /// Screen reader text for the total price of the cars leaving within 48 hours.
  ///
  /// In en, this message translates to:
  /// **'Total {amount} credits'**
  String pitBoardTotalSemantics(String amount);

  /// Shown when no car you don't own leaves the dealers within 48 hours.
  ///
  /// In en, this message translates to:
  /// **'Nothing leaves in the next 48 hours'**
  String get pitBoardNothingSoon;

  /// Section header listing the next cars to leave the dealers (shown when nothing leaves within 48 hours).
  ///
  /// In en, this message translates to:
  /// **'Next departures'**
  String get pitBoardNextDepartures;

  /// Empty state title when the user already owns every car currently at the dealers.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get pitBoardAllCaughtUp;

  /// Empty state body when the user already owns every car currently at the dealers.
  ///
  /// In en, this message translates to:
  /// **'You own every car currently for sale at the dealers.'**
  String get pitBoardAllCaughtUpBody;

  /// Name of the used car dealer, shown in small caps next to a manufacturer, e.g. 'PORSCHE · USED'.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get sectionUsed;

  /// Name of the legend car dealer, shown in small caps next to a manufacturer, e.g. 'PORSCHE · LEGEND'.
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get sectionLegend;

  /// Title of the used car dealer screen.
  ///
  /// In en, this message translates to:
  /// **'Used cars'**
  String get usedTitle;

  /// Title of the legend car dealer screen.
  ///
  /// In en, this message translates to:
  /// **'Legend cars'**
  String get legendTitle;

  /// When the dealer rotation was last updated. The date is already formatted.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String updatedOn(String date);

  /// Shown next to the update date when the last refresh failed and cached data is displayed.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// Number of cars in a list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No cars} =1{1 car} other{{count} cars}}'**
  String carsCount(int count);

  /// Filter chip: show every car.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// Filter chip: only cars the user does not own.
  ///
  /// In en, this message translates to:
  /// **'Not owned'**
  String get filterNotOwned;

  /// Filter chip: only cars in normal stock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get filterAvailable;

  /// Dealer filter chip: cars that just arrived at the dealer.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get filterNew;

  /// Filter chip: only cars the user owns.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get filterOwned;

  /// Filter chip: only cars with limited stock.
  ///
  /// In en, this message translates to:
  /// **'Limited'**
  String get filterLimited;

  /// Filter chip: only sold-out cars.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get filterSoldOut;

  /// Stock state of a car at the dealer, lower case, used after a region code, e.g. 'JP · in stock'.
  ///
  /// In en, this message translates to:
  /// **'in stock'**
  String get stateNormal;

  /// Stock state: limited stock, lower case, e.g. 'JP · limited stock'.
  ///
  /// In en, this message translates to:
  /// **'limited stock'**
  String get stateLimited;

  /// Stock state: sold out, lower case, e.g. 'JP · sold out'.
  ///
  /// In en, this message translates to:
  /// **'sold out'**
  String get stateSoldOut;

  /// Marks a car that just arrived at the dealer, lower case, e.g. 'JP · new'.
  ///
  /// In en, this message translates to:
  /// **'new'**
  String get stateNew;

  /// Stock state value in the car detail grid.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get stockNormal;

  /// Stock state value in the car detail grid: limited stock.
  ///
  /// In en, this message translates to:
  /// **'Limited'**
  String get stockLimited;

  /// Stock state value in the car detail grid: sold out.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get stockSoldOut;

  /// Marks a car the user already owns.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get owned;

  /// Very short chip shown instead of the days-left chip for sold-out cars.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get soldOutChip;

  /// Compact chip with the days a car stays at the dealer ('d' = days). Shown in upper case. Keep it very short.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Last day} other{{count} d}}'**
  String daysShort(int count);

  /// Compact chip when the departure estimate is a range of days ('d' = days). Keep it very short.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max} d'**
  String daysShortRange(int min, int max);

  /// Days before a car leaves the dealer, in full words (used by screen readers and in the detail page).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Last day} =1{1 day left} other{{count} days left}}'**
  String daysLeft(int count);

  /// Chip on a car that leaves the dealer today. Shown in upper case.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get lastDay;

  /// Label of the price field in the car detail.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// Label of the estimated departure field (days before the car leaves the dealer) in the car detail.
  ///
  /// In en, this message translates to:
  /// **'Departure'**
  String get departure;

  /// Label of the stock state field in the car detail.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stock;

  /// Label: buying this car unlocks an engine that can be swapped into another car.
  ///
  /// In en, this message translates to:
  /// **'Engine swap'**
  String get engineSwap;

  /// Label: this car is also obtainable as a reward.
  ///
  /// In en, this message translates to:
  /// **'Reward'**
  String get reward;

  /// Reward source: a GT7 'Menu Book' (Café quest) with its number.
  ///
  /// In en, this message translates to:
  /// **'Menu Book {number}'**
  String rewardMenuBook(String number);

  /// Reward source: a mission, with its name.
  ///
  /// In en, this message translates to:
  /// **'Mission: {name}'**
  String rewardMission(String name);

  /// Gold medal requirement of a mission reward, lower case.
  ///
  /// In en, this message translates to:
  /// **'gold'**
  String get medalGold;

  /// Silver medal requirement of a mission reward, lower case.
  ///
  /// In en, this message translates to:
  /// **'silver'**
  String get medalSilver;

  /// Bronze medal requirement of a mission reward, lower case.
  ///
  /// In en, this message translates to:
  /// **'bronze'**
  String get medalBronze;

  /// Label: this car can be won from a GT7 roulette ticket.
  ///
  /// In en, this message translates to:
  /// **'Lottery'**
  String get lottery;

  /// Roulette ticket size (S, M or L) that can award this car.
  ///
  /// In en, this message translates to:
  /// **'Ticket {size}'**
  String lotteryTicket(String size);

  /// Primary button in the car detail: add this car to the user's collection.
  ///
  /// In en, this message translates to:
  /// **'Mark as owned'**
  String get markOwned;

  /// Primary button in the car detail when the car is already owned: tapping removes it from the collection.
  ///
  /// In en, this message translates to:
  /// **'Owned — remove'**
  String get ownedRemove;

  /// Accessibility label of the per-row ownership toggle in the garage when the car is not owned.
  ///
  /// In en, this message translates to:
  /// **'Mark {name} as owned'**
  String markOwnedTooltip(String name);

  /// Accessibility label of the per-row ownership toggle in the garage when the car is owned.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from owned cars'**
  String unmarkOwnedTooltip(String name);

  /// A price in GT7 credits. The amount is already formatted.
  ///
  /// In en, this message translates to:
  /// **'{amount} Cr'**
  String creditsAmount(String amount);

  /// Title of the collection screen.
  ///
  /// In en, this message translates to:
  /// **'Garage'**
  String get garageTitle;

  /// Small caption under the completion percentage in the garage ring, e.g. '41% complete'.
  ///
  /// In en, this message translates to:
  /// **'complete'**
  String get completion;

  /// Label above the owned / total counter in the garage.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get ownedLabel;

  /// Owned cars out of the catalog size.
  ///
  /// In en, this message translates to:
  /// **'{owned} / {total}'**
  String ownedOfTotal(String owned, String total);

  /// Screen reader text for the garage completion ring.
  ///
  /// In en, this message translates to:
  /// **'{owned} of {total} cars owned, {percent} percent'**
  String ownedOfTotalSemantics(int owned, int total, int percent);

  /// How many cars of the catalog the user does not own yet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Collection complete} =1{1 car to go} other{{count} cars to go}}'**
  String remainingCars(int count);

  /// Section header of the per-region completion bars in the garage.
  ///
  /// In en, this message translates to:
  /// **'By region'**
  String get byRegion;

  /// Label of the garage search field.
  ///
  /// In en, this message translates to:
  /// **'Car or brand'**
  String get searchLabel;

  /// Tooltip of the button that clears the garage search field.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// Region filter chip: every region.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get regionAll;

  /// Region filter chip / code for cars outside the listed regions.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get regionOther;

  /// Garage filter chip: show only owned cars.
  ///
  /// In en, this message translates to:
  /// **'Owned only'**
  String get ownedOnly;

  /// Tooltip of the garage sort menu button.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortBy;

  /// Sort option: by car name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// Sort option: by manufacturer.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get sortBrand;

  /// Sort option: by country / region.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get sortCountry;

  /// Empty state when filters or search hide every car.
  ///
  /// In en, this message translates to:
  /// **'No cars match these filters'**
  String get noCarsMatch;

  /// Button that resets search and filters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// Error shown when dealer data could not be loaded and nothing is cached.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load dealer data.'**
  String get dealerLoadError;

  /// Error shown when the car catalog could not be loaded and nothing is cached.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the car list.'**
  String get carListLoadError;

  /// Hint under a load error: pull the list down to retry.
  ///
  /// In en, this message translates to:
  /// **'Pull down to try again.'**
  String get pullToRetry;

  /// Title of the settings / about screen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Settings section header.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsSection;

  /// Explanation under the notification section header.
  ///
  /// In en, this message translates to:
  /// **'Alert me when a car I don\'t own arrives at a dealer (checked in the background about every 12 hours).'**
  String get notificationsDescription;

  /// Notification toggle for the used car dealer.
  ///
  /// In en, this message translates to:
  /// **'Used car dealer'**
  String get notifUsed;

  /// Notification toggle for the legend car dealer.
  ///
  /// In en, this message translates to:
  /// **'Legend dealer'**
  String get notifLegend;

  /// Settings section header / title of the language picker.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSection;

  /// Language option: follow the device language.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// Settings section header about cached data.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get dataSection;

  /// When dealer data was last downloaded.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get lastUpdated;

  /// Value of 'Last updated' when data was never downloaded.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get never;

  /// Number of cars in the GT7 car catalog.
  ///
  /// In en, this message translates to:
  /// **'Cars in catalog'**
  String get catalogSize;

  /// Number of cars the user owns.
  ///
  /// In en, this message translates to:
  /// **'Cars owned'**
  String get ownedCars;

  /// Button: download dealer data again.
  ///
  /// In en, this message translates to:
  /// **'Refresh dealer data'**
  String get refreshDealer;

  /// Button: download dealer data and the car catalog again.
  ///
  /// In en, this message translates to:
  /// **'Refresh all data'**
  String get refreshAll;

  /// Settings section header with credits and links.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// Author credit.
  ///
  /// In en, this message translates to:
  /// **'Made by {name}'**
  String madeBy(String name);

  /// Link to the author's GitHub profile.
  ///
  /// In en, this message translates to:
  /// **'OkilSaber on GitHub'**
  String get githubProfile;

  /// Credit and link to the third-party dealer data source.
  ///
  /// In en, this message translates to:
  /// **'Dealer data by ddm999/gt7info'**
  String get dataSource;

  /// Disclaimer in the about section.
  ///
  /// In en, this message translates to:
  /// **'Not affiliated with Polyphony Digital or Sony Interactive Entertainment.'**
  String get dataSourceNote;

  /// Link to the open-source licenses page.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get licenses;

  /// Snackbar shown when an external link cannot be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link.'**
  String get linkOpenError;

  /// Android notification channel name (shown in system notification settings).
  ///
  /// In en, this message translates to:
  /// **'Car alerts'**
  String get notifChannelName;

  /// Android notification channel description (shown in system notification settings).
  ///
  /// In en, this message translates to:
  /// **'New cars at the GT7 dealers'**
  String get notifChannelDescription;

  /// Notification title when one car you don't own arrives at a dealer.
  ///
  /// In en, this message translates to:
  /// **'New at the dealer'**
  String get notifSingleTitle;

  /// Notification body for one new car. The price is already formatted.
  ///
  /// In en, this message translates to:
  /// **'{name} is available for {price} Cr.'**
  String notifSingleBody(String name, String price);

  /// Notification body for one new car with limited stock. The price is already formatted.
  ///
  /// In en, this message translates to:
  /// **'{name} is available in limited stock for {price} Cr.'**
  String notifSingleBodyLimited(String name, String price);

  /// Notification title when several cars arrive at once; the body lists their names.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new car at the dealers} other{{count} new cars at the dealers}}'**
  String notifSummaryTitle(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'de',
        'en',
        'es',
        'fr',
        'it',
        'ja',
        'pt'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
