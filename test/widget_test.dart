import 'package:flutter_test/flutter_test.dart';
import 'package:ivalid_entrega/features/entregador/data/entregador_repository_exemplo.dart';
import 'package:ivalid_entrega/features/entregador/domain/entrega.dart';

void main() {
  group('código de entrega (repositório de exemplo)', () {
    test('código certo conclui a entrega', () async {
      final repo = EntregadorRepositoryExemplo();
      final r = await repo.concluirEntrega('of-1042', '48213');
      expect(r.tipo, TipoResultadoCodigo.ok);
    });

    test('primeiro erro deixa 2 tentativas', () async {
      final repo = EntregadorRepositoryExemplo();
      final r = await repo.concluirEntrega('of-1042', '00000');
      expect(r.tipo, TipoResultadoCodigo.incorreto);
      expect(r.tentativasRestantes, 2);
    });

    test('3 erros bloqueiam, mesmo com o código certo', () async {
      final repo = EntregadorRepositoryExemplo();
      await repo.concluirEntrega('of-1042', '00000');
      await repo.concluirEntrega('of-1042', '00001');
      final terceiro = await repo.concluirEntrega('of-1042', '00002');
      expect(terceiro.tipo, TipoResultadoCodigo.bloqueado);
      expect(terceiro.bloqueadoAte, isNotNull);

      final certo = await repo.concluirEntrega('of-1042', '48213');
      expect(certo.tipo, TipoResultadoCodigo.bloqueado);
    });
  });
}
