# Tiger Task: prompt de desenvolvimento

## 1. O que é

Desenvolva o Tiger Task, um app de checklist com timer pomodoro para desktop (Linux e Windows) e celular, sincronizados entre si. É uma aplicação só, com um único projeto e um único código, entregue assim:

- **Linux:** app instalado (Fedora, GNOME).
- **Windows:** app baixado por link no GitHub Releases.
- **Android:** APK baixado por link no GitHub Releases.
- **iPhone:** app web instalável (PWA), aberto por link no GitHub Pages e adicionado à Tela de Início pelo Safari.

Restrição do projeto: custo zero. Não usar conta paga da Apple, servidor próprio nem serviço pago.

Ele substitui o hábito de pedir lembretes soltos para uma IA. Todas as tarefas ficam num lugar só, e o app lembra o usuário do que falta. A checklist é o centro; o pomodoro existe para ajudar a concluir as tarefas.

## 2. Funcionalidades

### Tarefas
- Criar, editar, concluir, reabrir e apagar, no PC ou no celular.
- Só o título é obrigatório. Descrição, data, horário e estimativa de pomodoros são opcionais.
- Toda tarefa é criada pelo usuário. O app não traz tarefas prontas, não sugere e não cria tarefas por conta própria.
- As concluídas vão para um histórico com pomodoros feitos e tempo de foco.

### Pomodoro
- O timer sempre roda vinculado a uma tarefa.
- Os tempos são totalmente do usuário: foco, pausa curta, pausa longa e quantos pomodoros até a pausa longa. 25, 5, 15 e 4 são só os valores iniciais.
- Iniciar, pausar, retomar e cancelar. Pomodoro cancelado não conta.
- Ao terminar o último pomodoro estimado, perguntar se a tarefa acabou: "Concluir" ou "Mais um". O timer nunca conclui a tarefa sozinho.
- O tempo continua correto com o app minimizado ou a tela bloqueada.

### Lembretes no PC (Linux e Windows) e no Android
- No Android, tocar com o app fechado, a tela bloqueada e sem internet.
- No PC, tocar enquanto o app estiver rodando, inclusive em segundo plano.
- Tarefa com horário: avisar na hora e insistir a cada 15 min, até 3 avisos no total. Intervalo e quantidade são configuráveis.
- Ações na notificação: "Começar pomodoro", "Adiar 15 min" e "Feito".
- Resumo de manhã (09:00) e à noite (20:00), com horários configuráveis. O da noite oferece mover as pendentes para amanhã.
- Tarefas sem horário aparecem só nos resumos.
- Durante o foco, os outros lembretes esperam a pausa.
- Responder em um aparelho cancela o aviso no outro assim que os dois sincronizarem.

### Lembretes no iPhone
- Um app web não consegue agendar avisos com o app fechado sem um servidor. Por isso, o alerta usa o Calendário do iPhone.
- Tarefa com horário mostra o botão "Lembrar no iPhone", que gera um evento de calendário (.ics) com alerta. O usuário confirma no Calendário.
- Se a tarefa mudar ou for concluída, avisar que o alerta antigo continua no Calendário até ser apagado lá.
- Insistir, adiar pela notificação e resumos diários não existem no iPhone. Com o app aberto, mostrar na tela as tarefas atrasadas e as de hoje.
- O aviso de fim do pomodoro só é garantido com o app aberto. Ao reabrir, calcular o tempo decorrido corretamente.
- Deixar essas diferenças claras na interface, sem prometer o que o iPhone não faz.

### Instalação no iPhone
- Quem abrir o link no Safari vê instruções curtas: Compartilhar > Adicionar à Tela de Início.
- Orientar a instalar antes de criar tarefas ou vincular, porque os dados do Safari e os do app instalado podem ficar separados.
- Depois da primeira abertura, funcionar offline.

### Perfil
- Nome, foto e descrição, todos opcionais. Não pedir nenhum outro dado pessoal.

## 3. Dados e sincronização

- Não existe servidor próprio. Cada aparelho guarda a lista completa e funciona offline.
- Sem login, o app funciona normalmente em um aparelho só.
- Para sincronizar, o usuário entra com a conta Google dele nos dois aparelhos. Os dados ficam na pasta privada do app no Google Drive dele.
- Sincronizar ao abrir, depois de cada mudança e periodicamente com o app aberto. Com o app fechado, usar a tarefa em segundo plano do sistema: cerca de 15 min ou mais no Android. No iPhone, sincronizar só com o app aberto. Esses atrasos são aceitos.
- Mudanças feitas offline nos dois aparelhos devem ser combinadas sem perder tarefas. Se o mesmo campo mudou nos dois, vale a alteração mais recente. Exclusões também sincronizam.
- Um aparelho nunca pode sobrescrever as mudanças do outro no Drive.
- Isolar a sincronização atrás de uma interface, para trocar o Drive por um servidor próprio no futuro.
- Exportar e importar backup em arquivo.

## 4. Segurança

- Pedir ao Google somente a permissão `drive.appdata`. O app não acessa os outros arquivos do usuário.
- Fazer o login no navegador ou no fluxo oficial do Google. O app nunca recebe a senha nem salva o email.
- Criptografar tarefas e perfil no aparelho antes do envio, com biblioteca conhecida e auditada. Nunca criar criptografia própria.
- Guardar chaves e tokens no cofre do sistema (Keystore no Android, Secret Service no Linux, cofre de credenciais no Windows). Na web, usar chave não exportável da Web Crypto API e não guardar o token do Google de forma permanente, mesmo que isso exija novo login.
- Vincular o celular por QR code de uso único, válido por 5 min. O QR leva um segredo temporário, que abre uma cópia protegida da chave deixada no Drive. Apagar essa cópia após o uso ou a expiração.
- Gerar um código de recuperação para quem perder todos os aparelhos. Avisar que, sem aparelho e sem código, os dados são irrecuperáveis.
- Permitir desvincular um aparelho perdido, trocando a chave e orientando a revogar o acesso na conta Google.
- Não registrar conteúdo de tarefas, chaves ou tokens em logs. Não usar analytics.

## 5. Tecnologia

- Flutter, com um único código para Linux, Windows, Android e web. Não separar em projetos de PC e celular; só o layout se adapta ao tamanho da tela.
- Banco local SQLite no Linux, no Windows e no Android, e armazenamento persistente do navegador na web, atrás da mesma interface.
- Separar interface, regras do app, armazenamento, sincronização e notificações.
- Antes de implementar notificações, alarmes exatos e login Google, consultar a documentação atual e confirmar o suporte em cada plataforma.

## 6. Visual

O dono do projeto vai personalizar o design depois. Entregue uma interface simples e limpa, em português do Brasil, com cores, fontes e espaçamentos num único arquivo de tema. Não invista em animações nem identidade visual agora.

## 7. Fora da primeira versão

Equipes, tarefas compartilhadas, IA, integração com outros apps, tarefas que se repetem (previstas para depois), macOS, app nativo de iPhone, App Store, Play Store e servidor próprio.

## 8. Ordem de entrega

A prioridade é ter algo funcionando na tela o quanto antes. O dono do projeto vai ajustar a checklist, os tempos e o design a partir do app rodando, então manter o código fácil de mudar.

O app de Windows só pode ser gerado no Windows. Usar o GitHub Actions com máquina Windows, gratuito em repositório público, e testar num PC Windows real antes de declarar pronto.

O dono do projeto testa a versão web num iPhone 17e. Não declarar nada como pronto no iPhone sem esse teste.

Entregue uma etapa por vez, com testes, e espere aprovação antes de seguir.

1. Checklist offline, primeiro rodando no Linux para o dono ver, depois no Windows, no Android e no iPhone (web). Inclui um teste do lembrete pelo Calendário no iPhone real, antes de o resto depender dele.
2. Pomodoro vinculado às tarefas, com histórico.
3. Lembretes e resumos no Linux, no Windows e no Android, e lembrete pelo Calendário no iPhone.
4. Sincronização criptografada, QR code e recuperação.
5. Perfil, backup, APK e pacotes de Linux e Windows no GitHub Releases, e versão final no GitHub Pages.

## 9. Pronto quando

- Um lembrete toca no Android com o app fechado, a tela bloqueada e o modo avião ligado.
- No iPhone 17e, o app abre pelo link, instala na Tela de Início, funciona offline e o alerta do Calendário toca com o app fechado.
- Uma tarefa criada no PC aparece no celular em outra rede.
- Mudanças offline nos dois aparelhos se combinam sem perder tarefas.
- O arquivo no Drive não revela nenhum texto das tarefas.
- Um QR code usado ou expirado não vincula outro aparelho.
- O código de recuperação restaura os dados num aparelho novo.

## 10. Forma de trabalho

Não fazer commit, push nem criar branch sem ordem do dono do projeto. Deixar as mudanças prontas para ele revisar e commitar.
