// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'GT7 Companion';

  @override
  String get navPitBoard => 'Pit board';

  @override
  String get navUsed => 'Occasion';

  @override
  String get navLegend => 'Légende';

  @override
  String get navGarage => 'Garage';

  @override
  String get settingsTooltip => 'Réglages';

  @override
  String get pitBoardTitle => 'À acheter aujourd\'hui';

  @override
  String pitBoardLeavingSoon(int count) {
    return 'Part sous 48 h · $count';
  }

  @override
  String pitBoardTotal(String amount) {
    return 'Σ $amount';
  }

  @override
  String pitBoardTotalSemantics(String amount) {
    return 'Total $amount crédits';
  }

  @override
  String get pitBoardNothingSoon =>
      'Rien ne part dans les 48 prochaines heures';

  @override
  String get pitBoardNextDepartures => 'Prochains départs';

  @override
  String get pitBoardAllCaughtUp => 'Rien à rattraper';

  @override
  String get pitBoardAllCaughtUpBody =>
      'Vous possédez toutes les voitures actuellement en vente chez les concessionnaires.';

  @override
  String get sectionUsed => 'Occasion';

  @override
  String get sectionLegend => 'Légende';

  @override
  String get usedTitle => 'Occasion';

  @override
  String get legendTitle => 'Légende';

  @override
  String updatedOn(String date) {
    return 'MAJ $date';
  }

  @override
  String get offline => 'Hors ligne';

  @override
  String carsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voitures',
      one: '1 voiture',
      zero: 'Aucune voiture',
    );
    return '$_temp0';
  }

  @override
  String get filterAll => 'Toutes';

  @override
  String get filterNotOwned => 'Non possédées';

  @override
  String get filterAvailable => 'En stock';

  @override
  String get filterNew => 'Nouveau';

  @override
  String get filterOwned => 'Possédées';

  @override
  String get filterLimited => 'Limitées';

  @override
  String get filterSoldOut => 'Vendues';

  @override
  String get stateNormal => 'en stock';

  @override
  String get stateLimited => 'stock limité';

  @override
  String get stateSoldOut => 'vendue';

  @override
  String get stateNew => 'nouveau';

  @override
  String get stockNormal => 'En stock';

  @override
  String get stockLimited => 'Limité';

  @override
  String get stockSoldOut => 'Épuisé';

  @override
  String get owned => 'Possédée';

  @override
  String get soldOutChip => 'Vendu';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count j',
      zero: 'Dernier jour',
    );
    return '$_temp0';
  }

  @override
  String daysShortRange(int min, int max) {
    return '$min–$max j';
  }

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count jours',
      one: 'Encore 1 jour',
      zero: 'Dernier jour',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Dernier jour';

  @override
  String get price => 'Prix';

  @override
  String get departure => 'Départ';

  @override
  String get stock => 'Stock';

  @override
  String get engineSwap => 'Swap moteur';

  @override
  String get reward => 'Récompense';

  @override
  String rewardMenuBook(String number) {
    return 'Menu $number';
  }

  @override
  String rewardMission(String name) {
    return 'Mission : $name';
  }

  @override
  String get medalGold => 'or';

  @override
  String get medalSilver => 'argent';

  @override
  String get medalBronze => 'bronze';

  @override
  String get lottery => 'Loterie';

  @override
  String lotteryTicket(String size) {
    return 'Ticket $size';
  }

  @override
  String get markOwned => 'Marquer comme possédée';

  @override
  String get ownedRemove => 'Possédée — retirer';

  @override
  String markOwnedTooltip(String name) {
    return 'Marquer $name comme possédée';
  }

  @override
  String unmarkOwnedTooltip(String name) {
    return 'Retirer $name des voitures possédées';
  }

  @override
  String creditsAmount(String amount) {
    return '$amount Cr';
  }

  @override
  String get garageTitle => 'Garage';

  @override
  String get completion => 'complété';

  @override
  String get ownedLabel => 'Possédées';

  @override
  String ownedOfTotal(String owned, String total) {
    return '$owned / $total';
  }

  @override
  String ownedOfTotalSemantics(int owned, int total, int percent) {
    return '$owned voitures possédées sur $total, $percent pour cent';
  }

  @override
  String remainingCars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count voitures',
      one: 'Plus qu\'une voiture',
      zero: 'Collection complète',
    );
    return '$_temp0';
  }

  @override
  String get byRegion => 'Par région';

  @override
  String get searchLabel => 'Voiture ou marque';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String get regionAll => 'Toutes';

  @override
  String get regionOther => 'Autres';

  @override
  String get ownedOnly => 'Possédées uniquement';

  @override
  String get sortBy => 'Trier';

  @override
  String get sortName => 'Nom';

  @override
  String get sortBrand => 'Marque';

  @override
  String get sortCountry => 'Pays';

  @override
  String get noCarsMatch => 'Aucune voiture ne correspond à ces filtres';

  @override
  String get clearFilters => 'Réinitialiser les filtres';

  @override
  String get dealerLoadError => 'Impossible de charger les concessionnaires.';

  @override
  String get carListLoadError => 'Impossible de charger la liste des voitures.';

  @override
  String get pullToRetry => 'Tirez vers le bas pour réessayer.';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get notificationsSection => 'Notifications';

  @override
  String get notificationsDescription =>
      'M\'avertir quand une voiture que je ne possède pas arrive chez un concessionnaire (vérifié en arrière-plan environ toutes les 12 heures).';

  @override
  String get notifUsed => 'Concessionnaire d\'occasion';

  @override
  String get notifLegend => 'Concessionnaire Légende';

  @override
  String get languageSection => 'Langue';

  @override
  String get languageSystem => 'Langue du système';

  @override
  String get dataSection => 'Données';

  @override
  String get lastUpdated => 'Dernière mise à jour';

  @override
  String get never => 'Jamais';

  @override
  String get catalogSize => 'Voitures au catalogue';

  @override
  String get ownedCars => 'Voitures possédées';

  @override
  String get refreshDealer => 'Actualiser les concessionnaires';

  @override
  String get refreshAll => 'Tout actualiser';

  @override
  String get aboutSection => 'À propos';

  @override
  String madeBy(String name) {
    return 'Créé par $name';
  }

  @override
  String get githubProfile => 'OkilSaber sur GitHub';

  @override
  String get dataSource => 'Données concessionnaires : ddm999/gt7info';

  @override
  String get dataSourceNote =>
      'Application non affiliée à Polyphony Digital ni à Sony Interactive Entertainment.';

  @override
  String get licenses => 'Licences open source';

  @override
  String get linkOpenError => 'Impossible d\'ouvrir le lien.';

  @override
  String get notifChannelName => 'Alertes voitures';

  @override
  String get notifChannelDescription =>
      'Nouvelles voitures chez les concessionnaires GT7';

  @override
  String get notifSingleTitle => 'Nouveau chez le concessionnaire';

  @override
  String notifSingleBody(String name, String price) {
    return '$name est disponible pour $price Cr.';
  }

  @override
  String notifSingleBodyLimited(String name, String price) {
    return '$name est disponible en stock limité pour $price Cr.';
  }

  @override
  String notifSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouvelles voitures chez les concessionnaires',
      one: '1 nouvelle voiture chez les concessionnaires',
    );
    return '$_temp0';
  }
}
