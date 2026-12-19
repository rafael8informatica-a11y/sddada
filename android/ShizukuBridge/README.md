# ShizukuBridge — plugin Android v2 para Godot 4.3

Esta ponte Kotlin usa a API oficial `dev.rikka.shizuku` e implementa:

- detecção do Binder/serviço Shizuku (`pingBinder`);
- consulta de autorização (`checkSelfPermission`);
- chamada real de `Shizuku.requestPermission(2701)`;
- captura do resultado do pedido (`GRANTED`/`DENIED`);
- abertura do aplicativo Shizuku.

## Importante: o ZIP contém código-fonte, não um APK nem um AAR já compilado

O Android só carregará o singleton `ShizukuBridge` quando o plugin nativo estiver compilado em AAR, incluído no projeto e exportado com Gradle. Sem esse AAR, o botão do Godot não consegue chamar a API — esse foi o motivo da versão anterior não mostrar o pedido de permissão.

## Compilar o AAR

Requisitos: JDK 17, Android SDK, Gradle 8.7+ e internet para baixar dependências Maven. Na pasta `android/ShizukuBridge`, execute:

```bash
gradle :plugin:assembleDebug :plugin:assembleRelease
```

Depois copie os arquivos gerados:

```text
plugin/build/outputs/aar/plugin-debug.aar
  -> addons/ShizukuBridge/bin/debug/ShizukuBridge-debug.aar

plugin/build/outputs/aar/plugin-release.aar
  -> addons/ShizukuBridge/bin/release/ShizukuBridge-release.aar
```

Ative o plugin `ShizukuBridge` em Projeto > Configurações do Projeto > Plugins. Na predefinição Android, habilite Gradle Build e exporte novamente.

## Teste no aparelho

1. Instale e inicie o Shizuku (o serviço precisa estar ativo).
2. Abra o Career Vault exportado com o AAR acima.
3. Toque em **CONECTAR / PEDIR PERMISSÃO**.
4. O diálogo oficial de autorização do Shizuku deve aparecer.
5. Aceite e toque em **ATUALIZAR STATUS**. Deve aparecer `GRANTED`.

## Limite atual

Esta etapa corrige o fluxo de autorização. Ainda não implementa a cópia privilegiada de `Android/data` ou `Android/obb`. Para isso, é necessário acrescentar um `UserService` Shizuku (preferencialmente com AIDL) e testar as permissões efetivas no Android 14. O UID `shell` do Shizuku não é root e não pode ler os dados privados internos de outros apps (`/data/user/0/...`).
