import 'package:flutter_test/flutter_test.dart';
import 'package:neovie/ui/drugs_screen.dart';

void main() {
  test('the molecule in brackets goes on its own line', () {
    expect(splitDrugName('Prograf (tacrolimus)'), ('Prograf', 'tacrolimus'));
    expect(splitDrugName('Cellcept (mycophénolate mofétil)'), (
      'Cellcept',
      'mycophénolate mofétil',
    ));
    expect(splitDrugName('Paracétamol'), ('Paracétamol', null));
    expect(splitDrugName('(tacrolimus)'), ('(tacrolimus)', null));
    expect(splitDrugName('Vitamine D (1000 UI) gouttes'), (
      'Vitamine D (1000 UI) gouttes',
      null,
    ));
  });
}
