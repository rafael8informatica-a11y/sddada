# DFL 27 Career Vault — compilação pelo GitHub Actions

Este repositório foi preparado para compilar o plugin Android do Shizuku e exportar um APK de teste automaticamente no GitHub Actions.

## Como usar pelo celular

1. Extraia o ZIP deste projeto.
2. No GitHub, crie um repositório novo (por exemplo `DFL27-CareerVault`).
3. Envie **todos os arquivos e pastas que estão dentro do ZIP** para a raiz do repositório. A pasta `.github/workflows` também precisa ser enviada; se o app do GitHub não permitir criar essa pasta, use o site do GitHub no navegador em modo computador.
4. Aguarde a execução automática em **Actions**. Também é possível abrir **Actions → Build DFL 27 Career Vault (Android) → Run workflow**.
5. Quando terminar com sucesso, abra a execução e baixe o artefato `DFL27-CareerVault-Android`.
6. Dentro do artefato estará `DFL27-CareerVault-debug.apk`.

## O que o workflow faz

- Usa JDK 17, Android SDK e Gradle 8.9.
- Compila `ShizukuBridge` em AAR de debug e release.
- Coloca os AARs nas pastas do addon Godot.
- Baixa Godot 4.3.3 e os templates Android correspondentes.
- Instala o template Gradle Android e exporta o APK de debug ARM64.
- Publica o APK e os AARs como artefato do workflow.

## Importante

- O workflow é uma configuração de compilação; o APK só existirá depois que o GitHub Actions terminar com sucesso.
- O APK de CI é assinado com uma chave de depuração, apropriada para testes, não para publicação na Play Store.
- O código atual integra o pedido de autorização do Shizuku. Ele **ainda não implementa o UserService que lê/copia automaticamente `Android/data` e `Android/obb`**. Não interprete a autorização concedida como confirmação de que o backup dessas pastas já está pronto.
- O projeto foi preparado para o pipeline, mas a execução remota do workflow precisa confirmar se todas as dependências continuam disponíveis e se a compilação passa. Não há alegação de teste bem-sucedido no GitHub ainda.

## Se o Actions falhar

Abra a execução vermelha, expanda o primeiro passo com erro e copie a mensagem completa. O log identifica se a falha ocorreu ao compilar Kotlin/AAR, instalar o template Android ou exportar o APK.
