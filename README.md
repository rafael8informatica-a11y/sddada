# DFL 27 Career Vault — Godot 4.3+

Projeto-fonte mobile, com interface vertical e integração inicial preparada para Shizuku.

## Recursos do projeto
- Interface escura premium e orientação retrato.
- Seleção de pasta e criação/restauração de backups ZIP.
- Múltiplos arquivos ZIP com nome e data.
- Nova seção **Acesso avançado • Shizuku**: abrir o Shizuku, verificar se o serviço está ativo e solicitar autorização ao usuário.
- Código-fonte de um plugin Android v2 para Godot, usando a API oficial do Shizuku.

## Importante: estado da integração Shizuku
A ponte de autorização está implementada em código, mas o arquivo AAR nativo ainda precisa ser compilado. Portanto, o ZIP atual **não contém um APK pronto nem uma ponte nativa já compilada**. Sem o AAR, a tela do Godot informa que a integração nativa ainda não está compilada.

Além disso, autorização Shizuku e acesso efetivo aos arquivos são duas etapas diferentes. O plugin desta entrega verifica o serviço e pede a autorização. A operação privilegiada de leitura/cópia de `Android/data` e `Android/obb` por um UserService ainda precisa ser implementada e testada antes de afirmar que o backup automático dessas pastas funciona.

## Compilar a ponte Android (necessário para ativar os botões no APK)
É necessário um ambiente com JDK, Android SDK e Gradle:

1. Abra a pasta `android/ShizukuBridge` em Android Studio ou compile pelo Gradle.
2. Execute `:plugin:assembleDebug` e `:plugin:assembleRelease`.
3. Copie os AARs gerados:
   - `plugin/build/outputs/aar/plugin-debug.aar` para `addons/ShizukuBridge/bin/debug/ShizukuBridge-debug.aar`
   - `plugin/build/outputs/aar/plugin-release.aar` para `addons/ShizukuBridge/bin/release/ShizukuBridge-release.aar`
4. No Godot 4.3+, confirme o plugin `ShizukuBridge` em Projeto → Configurações do Projeto → Plugins.
5. Instale o modelo de compilação Android, crie um preset Android e habilite **Use Gradle Build**.
6. Exporte e instale o APK. Abra o Shizuku, inicie o serviço e use **Conectar / pedir permissão** no Career Vault.

## Como iniciar o Shizuku
- Instale o aplicativo Shizuku pelo site oficial: https://shizuku.rikka.app/
- No Android 11 ou superior, inicie-o usando Depuração sem fio (ou root, se já configurado).
- O Shizuku iniciado por ADB usa identidade `shell`; algumas operações continuam limitadas. Root tem privilégios diferentes.
- A autorização do Career Vault deve ser concedida explicitamente na tela do Shizuku.

## Pastas do DFL 27
A estrutura a investigar para o save é `data/ux/Save`, dentro da árvore de dados do jogo. `Android/obb` normalmente guarda recursos grandes do aplicativo e não deve ser tratado como pasta principal do save. O caminho final precisa ser confirmado no dispositivo e na versão instalada.

## Segurança
- Feche o DFL 27 antes de fazer backup ou restaurar.
- Faça uma cópia extra antes de sobrescrever qualquer arquivo.
- O aplicativo deve acessar somente caminhos escolhidos pelo usuário; não apaga dados do jogo automaticamente.

## Limitação desta entrega
O projeto-fonte foi atualizado, mas não foi compilado nem testado no Godot/Android nesta sessão. O APK não foi gerado. A integração nativa e, principalmente, a cópia privilegiada via UserService exigem compilação e teste no aparelho.


## Integração Shizuku (atenção)

O projeto inclui o código-fonte Kotlin da ponte de autorização. Para o diálogo real do Shizuku aparecer no APK, é obrigatório compilar o AAR conforme `android/ShizukuBridge/README.md`, manter os AARs nas pastas `addons/ShizukuBridge/bin/debug` e `bin/release`, ativar o plugin e exportar com Gradle Build. Este ZIP não contém APK nem AAR pré-compilado. A leitura/cópia privilegiada de arquivos ainda é uma etapa separada e não está declarada como pronta.

## Compilação automática pelo GitHub

Este projeto agora inclui `.github/workflows/android-apk.yml`. Envie o conteúdo do ZIP para um repositório GitHub e abra a aba **Actions**. O workflow compila os AARs do Shizuku e tenta exportar um APK Android de depuração. As instruções passo a passo para fazer isso pelo celular estão em `README_GITHUB.md`.

A compilação automática não significa que o backup privilegiado já esteja implementado: o UserService para ler/copiar `Android/data` e `Android/obb` ainda é uma etapa pendente.
