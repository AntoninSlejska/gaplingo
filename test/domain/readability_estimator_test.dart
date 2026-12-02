import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/domain/models/language_pack.dart';
import 'package:gaplingo/domain/nlp/readability_estimator.dart';

void main() {
  group('ReadabilityEstimator', () {
    test('scores simple English text lower CEFR than complex academic text', () {
      const simple =
          'Mia walks to the park. She sits on a bench. Birds sing in the trees. The sun is warm.';
      const complex =
          'Unusually low sea-level pressure over the tropical Atlantic induces upward atmospheric motion, after which air parcels travel westward aloft and descend over the eastern equatorial Pacific, amplifying coupled ocean-atmosphere variability.';

      final simpleLevel = ReadabilityEstimator.estimateCefr(
        simple,
        metric: 'flesch_kincaid_en',
      );
      final complexLevel = ReadabilityEstimator.estimateCefr(
        complex,
        metric: 'flesch_kincaid_en',
      );

      expect(simpleLevel.index, lessThanOrEqualTo(CefrLevel.a2.index));
      expect(complexLevel.index, greaterThanOrEqualTo(CefrLevel.c1.index));
    });

    test('scores simple German text lower CEFR than complex literary German', () {
      const simple =
          'Lena geht zum Bäcker. Sie kauft ein Brot. Der Hund sitzt vor der Tür. Es ist warm.';
      const complex =
          'Wenn irgendeine hinfällige Kunstreiterin in der Manege auf schwankendem Pferd vor einem unermüdlichen Publikum vom peitschenschwingenden erbarmungslosen Chef monatelang ohne Unterbrechung unter dem Brausen der Ventilatoren in die graue Zukunft getrieben würde, eilte vielleicht ein Besucher die Treppe hinab.';

      final simpleLevel = ReadabilityEstimator.estimateCefr(
        simple,
        metric: 'amstad_de',
      );
      final complexLevel = ReadabilityEstimator.estimateCefr(
        complex,
        metric: 'amstad_de',
      );

      expect(simpleLevel.index, lessThanOrEqualTo(CefrLevel.b1.index));
      expect(complexLevel.index, greaterThanOrEqualTo(CefrLevel.c1.index));
    });

    test('supports language-agnostic LIX fallback', () {
      const text =
          'Un chien court dans le parc. Il joue avec une balle rouge.';
      final level = ReadabilityEstimator.estimateCefr(text, metric: 'lix');
      expect(level.index, lessThanOrEqualTo(CefrLevel.b1.index));
    });
  });
}
