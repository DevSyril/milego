import 'package:flutter_test/flutter_test.dart';
import 'package:milego/core/of_name.dart';

void main() {
  test("« de » s'élide devant une voyelle, accentuée ou non", () {
    expect(ofName('Alimentation'), "d'Alimentation");
    expect(ofName('Épargne'), "d'Épargne");
    expect(ofName('école'), "d'école");
    expect(ofName('Loisirs'), 'de Loisirs');
    expect(ofName('Hôtel'), 'de Hôtel');
  });
}
