// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'GT7 Companion';

  @override
  String get navPitBoard => 'Pit board';

  @override
  String get navUsed => 'Gebraucht';

  @override
  String get navLegend => 'Legenden';

  @override
  String get navGarage => 'Garage';

  @override
  String get settingsTooltip => 'Einstellungen';

  @override
  String get pitBoardTitle => 'Heute kaufen';

  @override
  String pitBoardLeavingSoon(int count) {
    return 'Weg in 48 Std. · $count';
  }

  @override
  String pitBoardTotal(String amount) {
    return 'Σ $amount';
  }

  @override
  String pitBoardTotalSemantics(String amount) {
    return 'Gesamt $amount Credits';
  }

  @override
  String get pitBoardNothingSoon =>
      'Nichts verschwindet in den nächsten 48 Stunden';

  @override
  String get pitBoardNextDepartures => 'Nächste Abgänge';

  @override
  String get pitBoardAllCaughtUp => 'Alles erledigt';

  @override
  String get pitBoardAllCaughtUpBody =>
      'Du besitzt alle Autos, die gerade bei den Händlern angeboten werden.';

  @override
  String get sectionUsed => 'Gebraucht';

  @override
  String get sectionLegend => 'Legenden';

  @override
  String get usedTitle => 'Gebrauchtwagen';

  @override
  String get legendTitle => 'Legendäre Autos';

  @override
  String updatedOn(String date) {
    return 'Aktualisiert $date';
  }

  @override
  String get offline => 'Offline';

  @override
  String carsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Autos',
      one: '1 Auto',
      zero: 'Keine Autos',
    );
    return '$_temp0';
  }

  @override
  String get filterAll => 'Alle';

  @override
  String get filterNotOwned => 'Nicht besessen';

  @override
  String get filterAvailable => 'Verfügbar';

  @override
  String get filterNew => 'Neu';

  @override
  String get filterOwned => 'Besessen';

  @override
  String get filterLimited => 'Limitiert';

  @override
  String get filterSoldOut => 'Ausverkauft';

  @override
  String get stateNormal => 'verfügbar';

  @override
  String get stateLimited => 'limitiert';

  @override
  String get stateSoldOut => 'ausverkauft';

  @override
  String get stateNew => 'neu';

  @override
  String get stockNormal => 'Verfügbar';

  @override
  String get stockLimited => 'Limitiert';

  @override
  String get stockSoldOut => 'Ausverkauft';

  @override
  String get owned => 'Besessen';

  @override
  String get soldOutChip => 'Weg';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count T',
      zero: 'Letzter Tag',
    );
    return '$_temp0';
  }

  @override
  String daysShortRange(int min, int max) {
    return '$min–$max T';
  }

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Tage',
      one: 'Noch 1 Tag',
      zero: 'Letzter Tag',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Letzter Tag';

  @override
  String get price => 'Preis';

  @override
  String get departure => 'Abgang';

  @override
  String get stock => 'Bestand';

  @override
  String get engineSwap => 'Motortausch';

  @override
  String get reward => 'Belohnung';

  @override
  String rewardMenuBook(String number) {
    return 'Menübuch $number';
  }

  @override
  String rewardMission(String name) {
    return 'Mission: $name';
  }

  @override
  String get medalGold => 'Gold';

  @override
  String get medalSilver => 'Silber';

  @override
  String get medalBronze => 'Bronze';

  @override
  String get lottery => 'Lotterie';

  @override
  String lotteryTicket(String size) {
    return 'Ticket $size';
  }

  @override
  String get markOwned => 'Als besessen markieren';

  @override
  String get ownedRemove => 'Besessen — entfernen';

  @override
  String markOwnedTooltip(String name) {
    return '$name als besessen markieren';
  }

  @override
  String unmarkOwnedTooltip(String name) {
    return '$name aus den besessenen Autos entfernen';
  }

  @override
  String creditsAmount(String amount) {
    return '$amount Cr.';
  }

  @override
  String get garageTitle => 'Garage';

  @override
  String get completion => 'komplett';

  @override
  String get ownedLabel => 'Besessen';

  @override
  String ownedOfTotal(String owned, String total) {
    return '$owned / $total';
  }

  @override
  String ownedOfTotalSemantics(int owned, int total, int percent) {
    return '$owned von $total Autos besessen, $percent Prozent';
  }

  @override
  String remainingCars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Autos',
      one: 'Noch 1 Auto',
      zero: 'Sammlung komplett',
    );
    return '$_temp0';
  }

  @override
  String get byRegion => 'Nach Region';

  @override
  String get searchLabel => 'Auto oder Marke';

  @override
  String get clearSearch => 'Suche löschen';

  @override
  String get regionAll => 'Alle';

  @override
  String get regionOther => 'Andere';

  @override
  String get ownedOnly => 'Nur besessene';

  @override
  String get sortBy => 'Sortieren';

  @override
  String get sortName => 'Name';

  @override
  String get sortBrand => 'Marke';

  @override
  String get sortCountry => 'Land';

  @override
  String get noCarsMatch => 'Keine Autos passen zu diesen Filtern';

  @override
  String get clearFilters => 'Filter zurücksetzen';

  @override
  String get dealerLoadError => 'Händlerdaten konnten nicht geladen werden.';

  @override
  String get carListLoadError => 'Autoliste konnte nicht geladen werden.';

  @override
  String get pullToRetry => 'Zum Wiederholen nach unten ziehen.';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get notificationsSection => 'Benachrichtigungen';

  @override
  String get notificationsDescription =>
      'Benachrichtige mich, wenn ein Auto, das ich nicht besitze, bei einem Händler eintrifft (Prüfung im Hintergrund etwa alle 12 Stunden).';

  @override
  String get notifUsed => 'Gebrauchtwagenhändler';

  @override
  String get notifLegend => 'Legendenhändler';

  @override
  String get languageSection => 'Sprache';

  @override
  String get languageSystem => 'Systemsprache';

  @override
  String get dataSection => 'Daten';

  @override
  String get lastUpdated => 'Zuletzt aktualisiert';

  @override
  String get never => 'Nie';

  @override
  String get catalogSize => 'Autos im Katalog';

  @override
  String get ownedCars => 'Besessene Autos';

  @override
  String get refreshDealer => 'Händlerdaten aktualisieren';

  @override
  String get refreshAll => 'Alles aktualisieren';

  @override
  String get aboutSection => 'Über';

  @override
  String madeBy(String name) {
    return 'Erstellt von $name';
  }

  @override
  String get githubProfile => 'OkilSaber auf GitHub';

  @override
  String get dataSource => 'Händlerdaten von ddm999/gt7info';

  @override
  String get dataSourceNote =>
      'Nicht mit Polyphony Digital oder Sony Interactive Entertainment verbunden.';

  @override
  String get licenses => 'Open-Source-Lizenzen';

  @override
  String get linkOpenError => 'Link konnte nicht geöffnet werden.';

  @override
  String get notifChannelName => 'Auto-Alarme';

  @override
  String get notifChannelDescription => 'Neue Autos bei den GT7-Händlern';

  @override
  String get notifSingleTitle => 'Neu beim Händler';

  @override
  String notifSingleBody(String name, String price) {
    return '$name ist für $price Cr. verfügbar.';
  }

  @override
  String notifSingleBodyLimited(String name, String price) {
    return '$name ist limitiert für $price Cr. verfügbar.';
  }

  @override
  String notifSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Autos bei den Händlern',
      one: '1 neues Auto bei den Händlern',
    );
    return '$_temp0';
  }
}
