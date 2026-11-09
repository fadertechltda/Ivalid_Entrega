# Ivalid Entrega

App móvel dos entregadores do Ivalid (Flutter). Segue o design system do
Ivalid_Flutter (`AppColors`, `AppTokens`, `IvalidCard`, `PageHeader`,
`StatTile`, claro e escuro) e conversa só com a WEB_API.

## Como rodar pela primeira vez

A pasta tem `lib/`, `test/`, `pubspec.yaml` e `docs/`. Faltam as pastas de
plataforma (`android/`, `ios/`), que o Flutter gera:

```bash
cd C:\Projetos\Ivalid_Entrega
flutter create --org br.com.ivalid --project-name ivalid_entrega --platforms android,ios .
flutter pub get
```

Se o `flutter create` sobrescrever `lib/main.dart`, restaure o arquivo do Git.
Depois aplique as permissões de localização de
[`docs/permissoes-plataformas.md`](docs/permissoes-plataformas.md) e rode:

```bash
flutter analyze
flutter test
flutter run
```

## O que já funciona

14 telas do protótipo, com dados de exemplo:

- Cadastro do entregador parceiro: boas-vindas, dados, veículo, CNH, fotos,
  selfie com prova de vida e análise.
- Operação: início (ficar online), oferta de 30 s, retirada, entrega com
  código de 5 dígitos, entrega concluída, ganhos e perfil.
- Regras de negócio testadas (`test/`): CPF, número da CNH (dígitos
  verificadores), categoria, tempo de habilitação, validade, EAR, curso de
  motofrete, placa, cilindrada e idade do veículo.
- Localização em tempo real (`core/location/rastreamento_service.dart`):
  permissão, GPS desligado, serviço em primeiro plano no Android e envio à API
  a cada 5 s (entrega) ou 30 s (online).

Login e ativação (`lib/features/auth/`): o entregador entra com e-mail e senha
ou ativa a conta com o código recebido. O botão "Entrar como demonstração" só
aparece em modo debug e abre o app com dados de exemplo, sem login. Para testar
com a API local, veja `docs/permissoes-plataformas.md`.

## O que ainda é simulado

| Parte | Hoje | Depois |
|---|---|---|
| API | `EntregadorRepositoryExemplo` | implementação com `ApiClient` e token do Supabase, quando os endpoints existirem |
| Login | feito (Supabase Auth + `GET api/app/entregadores/me`), falta testar com a API | recuperação de senha |
| Ativação da conta | tela pronta; usa `POST api/app/entregadores/ativacao` | código gerado pelo painel do mercado e pela Equipe Ivalid |
| Câmera e OCR | toque marca a foto como feita | `camera` + ML Kit de texto no aparelho |
| Prova de vida | `ProvaDeVidaServiceExemplo` (sempre aprova) | ML Kit de rosto, desafio sorteado pela API |
| Mapa | desenho ilustrativo | mapa com OpenStreetMap |

Trocar o exemplo pelo real é mudar dois objetos em `lib/main.dart`; as telas
não mudam.

## Estrutura

```
lib/
  core/        tema, widgets compartilhados, utilitários, localização
  features/
    entregador/  contrato do repositório, modelos e dados de exemplo
    cadastro/    regras de negócio, estado e telas do cadastro
    operacao/    estado e telas do entregador aprovado
```

## Decisões em aberto

- Como o app do cliente acompanha a posição do entregador: consulta
  periódica à API ou canal em tempo real.
- Regras por cidade (cilindrada mínima, idade da moto): hoje constantes de
  exemplo em `regras_entrega.dart`; devem vir da API (tabela `regras_entrega`).
