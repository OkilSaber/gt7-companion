// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'GT7 Companion';

  @override
  String get navPitBoard => 'Pit board';

  @override
  String get navUsed => 'Usate';

  @override
  String get navLegend => 'Leggende';

  @override
  String get navGarage => 'Garage';

  @override
  String get settingsTooltip => 'Impostazioni';

  @override
  String get pitBoardTitle => 'Da comprare oggi';

  @override
  String pitBoardLeavingSoon(int count) {
    return 'Parte entro 48 h · $count';
  }

  @override
  String pitBoardTotal(String amount) {
    return 'Σ $amount';
  }

  @override
  String pitBoardTotalSemantics(String amount) {
    return 'Totale $amount crediti';
  }

  @override
  String get pitBoardNothingSoon =>
      'Nessuna auto in partenza nelle prossime 48 ore';

  @override
  String get pitBoardNextDepartures => 'Prossime partenze';

  @override
  String get pitBoardAllCaughtUp => 'Tutto fatto';

  @override
  String get pitBoardAllCaughtUpBody =>
      'Possiedi tutte le auto attualmente in vendita presso i concessionari.';

  @override
  String get sectionUsed => 'Usate';

  @override
  String get sectionLegend => 'Leggende';

  @override
  String get usedTitle => 'Auto usate';

  @override
  String get legendTitle => 'Auto leggendarie';

  @override
  String updatedOn(String date) {
    return 'Aggiornato $date';
  }

  @override
  String get offline => 'Offline';

  @override
  String carsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count auto',
      one: '1 auto',
      zero: 'Nessuna auto',
    );
    return '$_temp0';
  }

  @override
  String get filterAll => 'Tutte';

  @override
  String get filterNotOwned => 'Non possedute';

  @override
  String get filterAvailable => 'Disponibili';

  @override
  String get filterNew => 'Nuove';

  @override
  String get filterOwned => 'Possedute';

  @override
  String get filterLimited => 'Limitate';

  @override
  String get filterSoldOut => 'Esaurite';

  @override
  String get stateNormal => 'disponibile';

  @override
  String get stateLimited => 'scorta limitata';

  @override
  String get stateSoldOut => 'esaurita';

  @override
  String get stateNew => 'nuova';

  @override
  String get stockNormal => 'Disponibile';

  @override
  String get stockLimited => 'Limitata';

  @override
  String get stockSoldOut => 'Esaurita';

  @override
  String get owned => 'Posseduta';

  @override
  String get soldOutChip => 'Esaurita';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count g',
      zero: 'Ultimo giorno',
    );
    return '$_temp0';
  }

  @override
  String daysShortRange(int min, int max) {
    return '$min–$max g';
  }

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ancora $count giorni',
      one: 'Ancora 1 giorno',
      zero: 'Ultimo giorno',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Ultimo giorno';

  @override
  String get price => 'Prezzo';

  @override
  String get departure => 'Partenza';

  @override
  String get stock => 'Scorta';

  @override
  String get engineSwap => 'Cambio motore';

  @override
  String get reward => 'Ricompensa';

  @override
  String rewardMenuBook(String number) {
    return 'Menu Book $number';
  }

  @override
  String rewardMission(String name) {
    return 'Missione: $name';
  }

  @override
  String get medalGold => 'oro';

  @override
  String get medalSilver => 'argento';

  @override
  String get medalBronze => 'bronzo';

  @override
  String get lottery => 'Lotteria';

  @override
  String lotteryTicket(String size) {
    return 'Ticket $size';
  }

  @override
  String get markOwned => 'Segna come posseduta';

  @override
  String get ownedRemove => 'Posseduta — rimuovi';

  @override
  String markOwnedTooltip(String name) {
    return 'Segna $name come posseduta';
  }

  @override
  String unmarkOwnedTooltip(String name) {
    return 'Rimuovi $name dalle auto possedute';
  }

  @override
  String creditsAmount(String amount) {
    return '$amount Cr.';
  }

  @override
  String get garageTitle => 'Garage';

  @override
  String get completion => 'completato';

  @override
  String get ownedLabel => 'Possedute';

  @override
  String ownedOfTotal(String owned, String total) {
    return '$owned / $total';
  }

  @override
  String ownedOfTotalSemantics(int owned, int total, int percent) {
    return '$owned auto possedute su $total, $percent per cento';
  }

  @override
  String remainingCars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mancano $count auto',
      one: 'Manca 1 auto',
      zero: 'Collezione completa',
    );
    return '$_temp0';
  }

  @override
  String get byRegion => 'Per regione';

  @override
  String get searchLabel => 'Auto o marca';

  @override
  String get clearSearch => 'Cancella ricerca';

  @override
  String get regionAll => 'Tutte';

  @override
  String get regionOther => 'Altre';

  @override
  String get ownedOnly => 'Solo possedute';

  @override
  String get sortBy => 'Ordina';

  @override
  String get sortName => 'Nome';

  @override
  String get sortBrand => 'Marca';

  @override
  String get sortCountry => 'Paese';

  @override
  String get noCarsMatch => 'Nessuna auto corrisponde ai filtri';

  @override
  String get clearFilters => 'Azzera filtri';

  @override
  String get dealerLoadError =>
      'Impossibile caricare i dati dei concessionari.';

  @override
  String get carListLoadError => 'Impossibile caricare l\'elenco delle auto.';

  @override
  String get pullToRetry => 'Trascina verso il basso per riprovare.';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get notificationsSection => 'Notifiche';

  @override
  String get notificationsDescription =>
      'Avvisami quando arriva presso un concessionario un\'auto che non possiedo (controllo in background circa ogni 12 ore).';

  @override
  String get notifUsed => 'Concessionario usato';

  @override
  String get notifLegend => 'Concessionario Leggende';

  @override
  String get languageSection => 'Lingua';

  @override
  String get languageSystem => 'Lingua di sistema';

  @override
  String get dataSection => 'Dati';

  @override
  String get lastUpdated => 'Ultimo aggiornamento';

  @override
  String get never => 'Mai';

  @override
  String get catalogSize => 'Auto in catalogo';

  @override
  String get ownedCars => 'Auto possedute';

  @override
  String get refreshDealer => 'Aggiorna concessionari';

  @override
  String get refreshAll => 'Aggiorna tutto';

  @override
  String get aboutSection => 'Informazioni';

  @override
  String madeBy(String name) {
    return 'Creato da $name';
  }

  @override
  String get githubProfile => 'OkilSaber su GitHub';

  @override
  String get dataSource => 'Dati dei concessionari: ddm999/gt7info';

  @override
  String get dataSourceNote =>
      'Non affiliata a Polyphony Digital né a Sony Interactive Entertainment.';

  @override
  String get licenses => 'Licenze open source';

  @override
  String get linkOpenError => 'Impossibile aprire il link.';

  @override
  String get notifChannelName => 'Avvisi auto';

  @override
  String get notifChannelDescription => 'Nuove auto presso i concessionari GT7';

  @override
  String get notifSingleTitle => 'Novità dal concessionario';

  @override
  String notifSingleBody(String name, String price) {
    return '$name è disponibile a $price Cr.';
  }

  @override
  String notifSingleBodyLimited(String name, String price) {
    return '$name è disponibile in scorta limitata a $price Cr.';
  }

  @override
  String notifSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuove auto presso i concessionari',
      one: '1 nuova auto presso i concessionari',
    );
    return '$_temp0';
  }
}
