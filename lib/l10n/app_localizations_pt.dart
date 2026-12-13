// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'GT7 Companion';

  @override
  String get navPitBoard => 'Pit board';

  @override
  String get navUsed => 'Usados';

  @override
  String get navLegend => 'Lendários';

  @override
  String get navGarage => 'Garagem';

  @override
  String get settingsTooltip => 'Ajustes';

  @override
  String get pitBoardTitle => 'Comprar hoje';

  @override
  String pitBoardLeavingSoon(int count) {
    return 'Sai em 48 h · $count';
  }

  @override
  String pitBoardTotal(String amount) {
    return 'Σ $amount';
  }

  @override
  String pitBoardTotalSemantics(String amount) {
    return 'Total de $amount créditos';
  }

  @override
  String get pitBoardNothingSoon => 'Nada sai nas próximas 48 horas';

  @override
  String get pitBoardNextDepartures => 'Próximas saídas';

  @override
  String get pitBoardAllCaughtUp => 'Tudo em dia';

  @override
  String get pitBoardAllCaughtUpBody =>
      'Você já tem todos os carros à venda nas concessionárias.';

  @override
  String get sectionUsed => 'Usados';

  @override
  String get sectionLegend => 'Lendários';

  @override
  String get usedTitle => 'Carros usados';

  @override
  String get legendTitle => 'Carros lendários';

  @override
  String updatedOn(String date) {
    return 'Atualizado $date';
  }

  @override
  String get offline => 'Offline';

  @override
  String carsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carros',
      one: '1 carro',
      zero: 'Nenhum carro',
    );
    return '$_temp0';
  }

  @override
  String get filterAll => 'Todos';

  @override
  String get filterNotOwned => 'Não tenho';

  @override
  String get filterAvailable => 'Em estoque';

  @override
  String get filterNew => 'Novo';

  @override
  String get filterOwned => 'Tenho';

  @override
  String get filterLimited => 'Limitados';

  @override
  String get filterSoldOut => 'Esgotados';

  @override
  String get stateNormal => 'em estoque';

  @override
  String get stateLimited => 'estoque limitado';

  @override
  String get stateSoldOut => 'esgotado';

  @override
  String get stateNew => 'novo';

  @override
  String get stockNormal => 'Em estoque';

  @override
  String get stockLimited => 'Limitado';

  @override
  String get stockSoldOut => 'Esgotado';

  @override
  String get owned => 'Tenho';

  @override
  String get soldOutChip => 'Esgotado';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count d',
      zero: 'Último dia',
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
      other: 'Faltam $count dias',
      one: 'Falta 1 dia',
      zero: 'Último dia',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Último dia';

  @override
  String get price => 'Preço';

  @override
  String get departure => 'Saída';

  @override
  String get stock => 'Estoque';

  @override
  String get engineSwap => 'Troca de motor';

  @override
  String get reward => 'Recompensa';

  @override
  String rewardMenuBook(String number) {
    return 'Menu Book $number';
  }

  @override
  String rewardMission(String name) {
    return 'Missão: $name';
  }

  @override
  String get medalGold => 'ouro';

  @override
  String get medalSilver => 'prata';

  @override
  String get medalBronze => 'bronze';

  @override
  String get lottery => 'Sorteio';

  @override
  String lotteryTicket(String size) {
    return 'Ticket $size';
  }

  @override
  String get markOwned => 'Marcar como adquirido';

  @override
  String get ownedRemove => 'Adquirido — remover';

  @override
  String markOwnedTooltip(String name) {
    return 'Marcar $name como adquirido';
  }

  @override
  String unmarkOwnedTooltip(String name) {
    return 'Remover $name dos carros adquiridos';
  }

  @override
  String creditsAmount(String amount) {
    return '$amount Cr.';
  }

  @override
  String get garageTitle => 'Garagem';

  @override
  String get completion => 'completo';

  @override
  String get ownedLabel => 'Adquiridos';

  @override
  String ownedOfTotal(String owned, String total) {
    return '$owned / $total';
  }

  @override
  String ownedOfTotalSemantics(int owned, int total, int percent) {
    return '$owned de $total carros adquiridos, $percent por cento';
  }

  @override
  String remainingCars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count carros',
      one: 'Falta 1 carro',
      zero: 'Coleção completa',
    );
    return '$_temp0';
  }

  @override
  String get byRegion => 'Por região';

  @override
  String get searchLabel => 'Carro ou marca';

  @override
  String get clearSearch => 'Limpar busca';

  @override
  String get regionAll => 'Todas';

  @override
  String get regionOther => 'Outras';

  @override
  String get ownedOnly => 'Só adquiridos';

  @override
  String get sortBy => 'Ordenar';

  @override
  String get sortName => 'Nome';

  @override
  String get sortBrand => 'Marca';

  @override
  String get sortCountry => 'País';

  @override
  String get noCarsMatch => 'Nenhum carro corresponde a esses filtros';

  @override
  String get clearFilters => 'Limpar filtros';

  @override
  String get dealerLoadError =>
      'Não foi possível carregar os dados das concessionárias.';

  @override
  String get carListLoadError => 'Não foi possível carregar a lista de carros.';

  @override
  String get pullToRetry => 'Deslize para baixo para tentar de novo.';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get notificationsSection => 'Notificações';

  @override
  String get notificationsDescription =>
      'Avisar quando um carro que não tenho chegar a uma concessionária (verificado em segundo plano a cada 12 horas, aproximadamente).';

  @override
  String get notifUsed => 'Concessionária de usados';

  @override
  String get notifLegend => 'Concessionária de Lendários';

  @override
  String get languageSection => 'Idioma';

  @override
  String get languageSystem => 'Idioma do sistema';

  @override
  String get dataSection => 'Dados';

  @override
  String get lastUpdated => 'Última atualização';

  @override
  String get never => 'Nunca';

  @override
  String get catalogSize => 'Carros no catálogo';

  @override
  String get ownedCars => 'Carros adquiridos';

  @override
  String get refreshDealer => 'Atualizar concessionárias';

  @override
  String get refreshAll => 'Atualizar tudo';

  @override
  String get aboutSection => 'Sobre';

  @override
  String madeBy(String name) {
    return 'Criado por $name';
  }

  @override
  String get githubProfile => 'OkilSaber no GitHub';

  @override
  String get dataSource => 'Dados das concessionárias: ddm999/gt7info';

  @override
  String get dataSourceNote =>
      'Não é afiliado à Polyphony Digital nem à Sony Interactive Entertainment.';

  @override
  String get licenses => 'Licenças de código aberto';

  @override
  String get linkOpenError => 'Não foi possível abrir o link.';

  @override
  String get notifChannelName => 'Alertas de carros';

  @override
  String get notifChannelDescription =>
      'Novos carros nas concessionárias do GT7';

  @override
  String get notifSingleTitle => 'Novidade na concessionária';

  @override
  String notifSingleBody(String name, String price) {
    return '$name está disponível por $price Cr.';
  }

  @override
  String notifSingleBodyLimited(String name, String price) {
    return '$name está disponível em estoque limitado por $price Cr.';
  }

  @override
  String notifSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carros novos nas concessionárias',
      one: '1 carro novo nas concessionárias',
    );
    return '$_temp0';
  }
}
