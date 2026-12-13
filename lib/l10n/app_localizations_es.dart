// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'GT7 Companion';

  @override
  String get navPitBoard => 'Pit board';

  @override
  String get navUsed => 'Usados';

  @override
  String get navLegend => 'Legendarios';

  @override
  String get navGarage => 'Garaje';

  @override
  String get settingsTooltip => 'Ajustes';

  @override
  String get pitBoardTitle => 'Comprar hoy';

  @override
  String pitBoardLeavingSoon(int count) {
    return 'Se va en 48 h · $count';
  }

  @override
  String pitBoardTotal(String amount) {
    return 'Σ $amount';
  }

  @override
  String pitBoardTotalSemantics(String amount) {
    return 'Total: $amount créditos';
  }

  @override
  String get pitBoardNothingSoon => 'No se va nada en las próximas 48 horas';

  @override
  String get pitBoardNextDepartures => 'Próximas salidas';

  @override
  String get pitBoardAllCaughtUp => 'Todo al día';

  @override
  String get pitBoardAllCaughtUpBody =>
      'Ya tienes todos los coches que se venden ahora en los concesionarios.';

  @override
  String get sectionUsed => 'Usados';

  @override
  String get sectionLegend => 'Legendarios';

  @override
  String get usedTitle => 'Coches usados';

  @override
  String get legendTitle => 'Coches legendarios';

  @override
  String updatedOn(String date) {
    return 'Actualizado $date';
  }

  @override
  String get offline => 'Sin conexión';

  @override
  String carsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coches',
      one: '1 coche',
      zero: 'Ningún coche',
    );
    return '$_temp0';
  }

  @override
  String get filterAll => 'Todos';

  @override
  String get filterNotOwned => 'Sin tener';

  @override
  String get filterAvailable => 'En stock';

  @override
  String get filterNew => 'Nuevo';

  @override
  String get filterOwned => 'Tenidos';

  @override
  String get filterLimited => 'Limitados';

  @override
  String get filterSoldOut => 'Agotados';

  @override
  String get stateNormal => 'en stock';

  @override
  String get stateLimited => 'stock limitado';

  @override
  String get stateSoldOut => 'agotado';

  @override
  String get stateNew => 'nuevo';

  @override
  String get stockNormal => 'En stock';

  @override
  String get stockLimited => 'Limitado';

  @override
  String get stockSoldOut => 'Agotado';

  @override
  String get owned => 'Tenido';

  @override
  String get soldOutChip => 'Agotado';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count d',
      zero: 'Último día',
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
      other: 'Quedan $count días',
      one: 'Queda 1 día',
      zero: 'Último día',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Último día';

  @override
  String get price => 'Precio';

  @override
  String get departure => 'Salida';

  @override
  String get stock => 'Stock';

  @override
  String get engineSwap => 'Cambio de motor';

  @override
  String get reward => 'Recompensa';

  @override
  String rewardMenuBook(String number) {
    return 'Libro de menú $number';
  }

  @override
  String rewardMission(String name) {
    return 'Misión: $name';
  }

  @override
  String get medalGold => 'oro';

  @override
  String get medalSilver => 'plata';

  @override
  String get medalBronze => 'bronce';

  @override
  String get lottery => 'Lotería';

  @override
  String lotteryTicket(String size) {
    return 'Ticket $size';
  }

  @override
  String get markOwned => 'Marcar como tenido';

  @override
  String get ownedRemove => 'Tenido — quitar';

  @override
  String markOwnedTooltip(String name) {
    return 'Marcar $name como tenido';
  }

  @override
  String unmarkOwnedTooltip(String name) {
    return 'Quitar $name de los coches que tienes';
  }

  @override
  String creditsAmount(String amount) {
    return '$amount Cr.';
  }

  @override
  String get garageTitle => 'Garaje';

  @override
  String get completion => 'completado';

  @override
  String get ownedLabel => 'Tenidos';

  @override
  String ownedOfTotal(String owned, String total) {
    return '$owned / $total';
  }

  @override
  String ownedOfTotalSemantics(int owned, int total, int percent) {
    return '$owned de $total coches, $percent por ciento';
  }

  @override
  String remainingCars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count coches',
      one: 'Falta 1 coche',
      zero: 'Colección completa',
    );
    return '$_temp0';
  }

  @override
  String get byRegion => 'Por región';

  @override
  String get searchLabel => 'Coche o marca';

  @override
  String get clearSearch => 'Borrar búsqueda';

  @override
  String get regionAll => 'Todas';

  @override
  String get regionOther => 'Otras';

  @override
  String get ownedOnly => 'Solo tenidos';

  @override
  String get sortBy => 'Ordenar';

  @override
  String get sortName => 'Nombre';

  @override
  String get sortBrand => 'Marca';

  @override
  String get sortCountry => 'País';

  @override
  String get noCarsMatch => 'Ningún coche coincide con estos filtros';

  @override
  String get clearFilters => 'Borrar filtros';

  @override
  String get dealerLoadError =>
      'No se pudieron cargar los datos del concesionario.';

  @override
  String get carListLoadError => 'No se pudo cargar la lista de coches.';

  @override
  String get pullToRetry => 'Desliza hacia abajo para reintentar.';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get notificationsSection => 'Notificaciones';

  @override
  String get notificationsDescription =>
      'Avísame cuando llegue a un concesionario un coche que no tengo (se comprueba en segundo plano cada 12 horas aproximadamente).';

  @override
  String get notifUsed => 'Concesionario de usados';

  @override
  String get notifLegend => 'Concesionario Legendarios';

  @override
  String get languageSection => 'Idioma';

  @override
  String get languageSystem => 'Idioma del sistema';

  @override
  String get dataSection => 'Datos';

  @override
  String get lastUpdated => 'Última actualización';

  @override
  String get never => 'Nunca';

  @override
  String get catalogSize => 'Coches en el catálogo';

  @override
  String get ownedCars => 'Coches que tienes';

  @override
  String get refreshDealer => 'Actualizar concesionarios';

  @override
  String get refreshAll => 'Actualizar todo';

  @override
  String get aboutSection => 'Acerca de';

  @override
  String madeBy(String name) {
    return 'Creado por $name';
  }

  @override
  String get githubProfile => 'OkilSaber en GitHub';

  @override
  String get dataSource => 'Datos de concesionarios: ddm999/gt7info';

  @override
  String get dataSourceNote =>
      'No está afiliada a Polyphony Digital ni a Sony Interactive Entertainment.';

  @override
  String get licenses => 'Licencias de código abierto';

  @override
  String get linkOpenError => 'No se pudo abrir el enlace.';

  @override
  String get notifChannelName => 'Alertas de coches';

  @override
  String get notifChannelDescription =>
      'Coches nuevos en los concesionarios de GT7';

  @override
  String get notifSingleTitle => 'Novedad en el concesionario';

  @override
  String notifSingleBody(String name, String price) {
    return '$name ya está disponible por $price Cr.';
  }

  @override
  String notifSingleBodyLimited(String name, String price) {
    return '$name ya está disponible en stock limitado por $price Cr.';
  }

  @override
  String notifSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coches nuevos en los concesionarios',
      one: '1 coche nuevo en los concesionarios',
    );
    return '$_temp0';
  }
}
