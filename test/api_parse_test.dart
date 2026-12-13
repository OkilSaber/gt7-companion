import 'package:flutter_test/flutter_test.dart';
import 'package:gt7_companion/services/api_service.dart';

void main() {
  // Shape of the gran-turismo.com car list chunks (they switched from "…" to
  // `…` string literals, which silently broke the scraper before).
  const tuners = 'var e={tnr28:{id:`tnr28`,name:`Nissan`},tnr10:{id:"tnr10",name:"Daihatsu "}};';
  const countries = 'var e={carctry2:{id:`carctry2`,name:`Japan`},carctry12:{id:`carctry12`,name:`Sweden`}};';
  const carsJs = "var e={car102:{countryId:`carctry2`,id:`car102`,manufacturerId:`tnr28`,nameLong:`Nissan Skyline GTS-R (R31) '87`,x:1},"
      'car145:{countryId:"carctry2",manufacturerId:"tnr10",nameLong:"Daihatsu Copen \'02"},'
      'car9:{countryId:`carctry12`,manufacturerId:`tnr99`,nameLong:`Mystery Car`},'
      'car7:{manufacturerId:`tnr28`}};';

  test('parses backtick and double-quoted chunks, keeps apostrophes', () {
    final t = ApiService.parseLookupForTest(tuners, ApiService.lookupPattern('tnr'));
    final c = ApiService.parseLookupForTest(countries, ApiService.lookupPattern('carctry'));
    expect(t, {'tnr28': 'Nissan', 'tnr10': 'Daihatsu'});
    expect(c['carctry2'], 'Japan');

    final cars = ApiService.parseCarsJs(carsJs, t, c);
    expect(cars.map((x) => x.id), ['car102', 'car145', 'car9']);
    expect(cars[0].manufacturer, 'Nissan');
    expect(cars[0].name, "Skyline GTS-R (R31) '87"); // brand prefix stripped
    expect(cars[0].region, 'jp');
    expect(cars[1].name, "Copen '02");
    expect(cars[2].manufacturer, '');
    expect(cars[2].name, 'Mystery Car');
    expect(cars[2].region, 'other');
  });
}
