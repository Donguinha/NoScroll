# NoScroll

Protótipo para iPhone com duas abas web e filtros independentes de Reels e Shorts. SwiftUI e WKWebView, sem dependências externas no app. O bloqueio só vale dentro do NoScroll. Os aplicativos oficiais continuam intactos.

## Instalar no iPhone

1. Em um Mac com Xcode 16 ou superior, clone o projeto e abra o arquivo.

```sh
git clone https://github.com/Donguinha/NoScroll.git
cd NoScroll
open NoScroll.xcodeproj
```

2. Em Xcode → Settings → Accounts, adicione sua conta Apple gratuita.
3. Selecione o projeto e o target NoScroll → Signing & Capabilities. Marque Automatically manage signing e escolha seu Personal Team. Se o identificador estiver em uso, substitua com.donguinha.NoScroll por um identificador exclusivo.
4. Conecte o iPhone (iOS 16+), confirme a confiança no Mac e ative o Modo de Desenvolvedor em Ajustes → Privacidade e Segurança se solicitado.
5. Selecione o iPhone como destino e pressione ⌘R. Se solicitado, confirme o perfil em Ajustes → Geral → VPN e Gerenciamento de Dispositivo. Com Personal Team, execute novamente pelo Xcode quando o perfil expirar, normalmente após sete dias.

## Uso e limites

Deslize da borda esquerda para voltar. Puxe a página para atualizar. Alterar um filtro reinicia a respectiva aba. O modo escuro acompanha o sistema na interface nativa e depende de cada site no conteúdo.

O app injeta App/filters.js no documento principal. CSS oculta elementos conhecidos, e as regras de navegação verificam links e mudanças de histórico. A interface dos sites pode mudar e alguns vídeos podem passar. Reels enviados pelo Direct também são bloqueados. O modo de vídeo único fica para uma próxima versão.

A navegação principal fica restrita aos domínios das plataformas e a algumas páginas de autenticação do Google. Links externos e alguns fluxos de login não funcionarão. O Google pode recusar navegadores incorporados. Não há sincronização com sessões do Safari. O WebKit mantém os dados dos sites localmente. Use o menu do site para encerrar a sessão. O projeto não possui servidor próprio ou telemetria. Instagram e YouTube continuam aplicando suas políticas de dados.

## Validar

Na raiz do projeto, rode os testes de rotas com Node 20+ e compile no Mac sem assinatura.

```sh
node --test Tests/filters.test.js
xcodebuild -project NoScroll.xcodeproj -scheme NoScroll -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

No iPhone, teste login e reabertura após fechar o app, Direct, Stories, vídeos longos e inscrições. Confira se novos cards de vídeos curtos somem após rolar. Teste links para vídeos curtos com cada filtro ligado e desligado. Não compartilhe cookies, mensagens ou dados pessoais em relatos de erros.

Projeto independente, sem vínculo com Meta ou Google. Licença MIT.
