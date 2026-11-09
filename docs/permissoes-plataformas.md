# Permissões de localização (Android e iOS)

O Ivalid Entrega precisa da localização do entregador em tempo real: a cada
5 s durante uma entrega e a cada 30 s quando está online esperando ofertas. No
Android o rastreamento roda como serviço em primeiro plano, com notificação
fixa, para continuar com a tela apagada.

Estas alterações ficam nas pastas `android/` e `ios/`, que o `flutter create`
gera. Confira também o README do pacote
[geolocator](https://pub.dev/packages/geolocator), que traz as exigências de
`compileSdk` e de cada versão do Android.

## Android

`android/app/src/main/AndroidManifest.xml`, dentro de `<manifest>` e antes de
`<application>`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_LOCATION" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

`POST_NOTIFICATIONS` é pedida em tempo de execução no Android 13 ou mais novo;
sem ela a notificação do serviço não aparece (o rastreamento continua).

`INTERNET` é obrigatória no build de release (o `flutter create` só a põe nos
manifestos de debug e profile). Sem ela o login e a API não funcionam no app
instalado.

### API local no emulador (só desenvolvimento)

O emulador acessa a WEB_API do computador por `http://10.0.2.2:<porta>/`, e o
Android bloqueia HTTP sem criptografia. Crie
`android/app/src/debug/AndroidManifest.xml` (já existe depois do
`flutter create`) e deixe a tag `<application>` assim, só nesse arquivo:

```xml
<application android:usesCleartextTraffic="true" />
```

Rode com `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000/`
(troque a porta pela da API).

Quando a câmera real entrar (selfie e documentos), acrescentar também:

```xml
<uses-permission android:name="android.permission.CAMERA" />
```

## iOS

`ios/Runner/Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>O Ivalid Entrega usa sua localização para receber entregas e para o cliente acompanhar o pedido.</string>
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>O Ivalid Entrega usa sua localização durante a entrega, mesmo com a tela apagada.</string>
<key>UIBackgroundModes</key>
<array>
  <string>location</string>
</array>
```

## O que o app faz com a localização

- Pede a permissão só quando o entregador toca em "ficar online".
- Sem permissão ou com o GPS desligado, não fica online e mostra o botão que
  resolve (permitir, abrir configurações do app ou ligar o GPS).
- Offline, sem entrega, não rastreia.
- Cada leitura vai para a API: `POST /entregas/{id}/localizacao` durante a
  entrega e `PUT /entregadores/me/localizacao` quando só está online.
- Falha de rede ao enviar não interrompe a entrega; a próxima leitura tenta de
  novo.
