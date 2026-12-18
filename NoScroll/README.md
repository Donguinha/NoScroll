# NoScroll 0.2.0

## Atualizar pelo ZIP

Extraia em uma pasta nova e abra NoScroll.xcodeproj. Selecione seu Personal Team e mantenha o mesmo Bundle Identifier da instalação anterior. Instale por cima com ⌘R, sem excluir o aplicativo. Os sites podem pedir novo login.

## Novidades

- Instagram abre o Explorar em Somente pesquisa por padrão. Em Ajustes, selecione Sem vídeos ou Normal para recuperar a grade. O filtro de Reels continua independente.
- O filtro do feed procura rótulos de publicidade e sugestões em português, inglês e alguns termos em espanhol. Pode errar com legendas idênticas aos rótulos ou marcação diferente. Stories continuam visíveis por padrão. A opção de ocultá-los atua nos atalhos conhecidos.
- YouTube pode abrir em Inscrições e tenta desligar o controle de reprodução automática quando reconhecido. O filtro oculta espaços de anúncios conhecidos.
- O WebKit tenta bloquear alguns domínios de publicidade. O bloqueio opcional de rastreadores começa desligado. Limpar cache remove cache em disco e memória, preservando cookies.
- As regras são locais. Não há garantia de remoção de anúncios entre Stories ou dentro de vídeos. Se o feed falhar, desligue os filtros individualmente. Os testes simulam páginas, não substituem validação no iPhone.


Protótipo para iPhone com duas abas web e filtros independentes de Reels e Shorts. SwiftUI e WKWebView, sem dependências externas no app. O bloqueio só vale dentro do NoScroll. Os aplicativos oficiais continuam intactos.

## Instalar no iPhone

1. Em um Mac com Xcode 16 ou superior, clone o projeto e abra o arquivo.

```sh
git clone https://github.com/Donguinha/NoScroll.git
cd NoScroll/NoScroll
open NoScroll.xcodeproj
```

2. Em Xcode → Settings → Accounts, adicione sua conta Apple gratuita.
3. Selecione o projeto e o target NoScroll → Signing & Capabilities. Marque Automatically manage signing e escolha seu Personal Team. Se o identificador estiver em uso, substitua com.donguinha.noscroll.personal por um identificador exclusivo.
4. Conecte o iPhone (iOS 16+), confirme a confiança no Mac e ative o Modo de Desenvolvedor em Ajustes → Privacidade e Segurança se solicitado.
5. Selecione o iPhone como destino e pressione ⌘R. Se solicitado, confirme o perfil em Ajustes → Geral → VPN e Gerenciamento de Dispositivo. Com Personal Team, execute novamente pelo Xcode quando o perfil expirar, normalmente após sete dias.

## Uso e limites

Deslize da borda esquerda para voltar. Puxe a página para atualizar. Alterar um filtro reinicia a respectiva aba. O modo escuro acompanha o sistema na interface nativa e depende de cada site no conteúdo.

O app injeta App/filters.js no documento principal. CSS oculta elementos conhecidos, e as regras de navegação verificam links e mudanças de histórico. A interface dos sites pode mudar e alguns vídeos podem passar. Reels enviados pelo Direct também são bloqueados. O modo de vídeo único fica para uma próxima versão.

A navegação principal fica restrita aos domínios das plataformas e a algumas páginas de autenticação do Google. Links externos e alguns fluxos de login não funcionarão. O Google pode recusar navegadores incorporados. Não há sincronização com sessões do Safari. O WebKit mantém os dados dos sites localmente. Use o menu do site para encerrar a sessão. O projeto não possui servidor próprio ou telemetria. Instagram e YouTube continuam aplicando suas políticas de dados.

## Validar

Na raiz do projeto, rode os testes de rotas com Node 20+ e compile no Mac sem assinatura.

```sh
npm install --no-save --package-lock=false jsdom@24
node --test Tests/*.test.js
xcodebuild -project NoScroll.xcodeproj -scheme NoScroll -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

No iPhone, teste login e reabertura após fechar o app, Direct, Stories, vídeos longos e inscrições. Confira se novos cards de vídeos curtos somem após rolar. Teste links para vídeos curtos com cada filtro ligado e desligado. Não compartilhe cookies, mensagens ou dados pessoais em relatos de erros.

Projeto independente, sem vínculo com Meta ou Google. Licença MIT.
