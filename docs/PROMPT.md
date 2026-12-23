# Tiger Task: prompt de desenvolvimento

Itens com **[PROPOSTA]** ainda não foram confirmados pelo dono do projeto.

## 1. O que é

Desenvolva o Tiger Task, um app de checklist com timer pomodoro para desktop Linux (Fedora, GNOME) e celular Android **[PROPOSTA: Android]**, sincronizados entre si.

Ele substitui o hábito de pedir lembretes soltos para uma IA. Todas as tarefas ficam num lugar só, e o app lembra o usuário do que falta. A checklist é o centro; o pomodoro existe para ajudar a concluir as tarefas.

## 2. Funcionalidades

### Tarefas
- Criar, editar, concluir, reabrir e apagar, no PC ou no celular.
- Só o título é obrigatório. Descrição, data, horário e estimativa de pomodoros são opcionais.
- Tarefas que se repetem em dias da semana escolhidos. **[PROPOSTA]**
- As concluídas vão para um histórico com pomodoros feitos e tempo de foco.

### Pomodoro
- O timer sempre roda vinculado a uma tarefa.
- 25 min de foco, 5 min de pausa e 15 min de pausa a cada 4 pomodoros.
- Iniciar, pausar, retomar e cancelar. Pomodoro cancelado não conta.
- Ao terminar o último pomodoro estimado, perguntar se a tarefa acabou: "Concluir" ou "Mais um". O timer nunca conclui a tarefa sozinho.
- O tempo continua correto com o app minimizado ou a tela bloqueada.

### Lembretes
- No Android, tocar com o app fechado, a tela bloqueada e sem internet.
- No PC, tocar enquanto o app estiver rodando, inclusive em segundo plano.
- Tarefa com horário: avisar na hora e insistir a cada 15 min, até 3 avisos no total.
- Ações na notificação: "Começar pomodoro", "Adiar 15 min" e "Feito".
- Resumo de manhã (09:00) e à noite (20:00), com horários configuráveis. O da noite oferece mover as pendentes para amanhã.
- Tarefas sem horário aparecem só nos resumos.
- Durante o foco, os outros lembretes esperam a pausa.
- Responder em um aparelho cancela o aviso no outro assim que os dois sincronizarem.

### Perfil
- Nome, foto e descrição, todos opcionais. Não pedir nenhum outro dado pessoal.

## 3. Dados e sincronização

- Não existe servidor próprio. Cada aparelho guarda a lista completa e funciona offline.
- Sem login, o app funciona normalmente em um aparelho só.
- Para sincronizar, o usuário entra com a conta Google dele nos dois aparelhos. Os dados ficam na pasta privada do app no Google Drive dele.
- Sincronizar ao abrir, depois de cada mudança e periodicamente com o app aberto. Com o app fechado no Android, usar a tarefa periódica do sistema (cerca de 15 min ou mais). Esse atraso é aceito.
- Mudanças feitas offline nos dois aparelhos devem ser combinadas sem perder tarefas. Se o mesmo campo mudou nos dois, vale a alteração mais recente. Exclusões também sincronizam.
- Um aparelho nunca pode sobrescrever as mudanças do outro no Drive.
- Isolar a sincronização atrás de uma interface, para trocar o Drive por um servidor próprio no futuro.
- Exportar e importar backup em arquivo.

## 4. Segurança

- Pedir ao Google somente a permissão `drive.appdata`. O app não acessa os outros arquivos do usuário.
- Fazer o login no navegador ou no fluxo oficial do Google. O app nunca recebe a senha nem salva o email.
- Criptografar tarefas e perfil no aparelho antes do envio, com biblioteca conhecida e auditada. Nunca criar criptografia própria.
- Guardar chaves e tokens no cofre do sistema (Keystore no Android, Secret Service no Linux).
- Vincular o celular por QR code de uso único, válido por 5 min. O QR leva um segredo temporário, que abre uma cópia protegida da chave deixada no Drive. Apagar essa cópia após o uso ou a expiração.
- Gerar um código de recuperação para quem perder todos os aparelhos. Avisar que, sem aparelho e sem código, os dados são irrecuperáveis.
- Permitir desvincular um aparelho perdido, trocando a chave e orientando a revogar o acesso na conta Google.
- Não registrar conteúdo de tarefas, chaves ou tokens em logs. Não usar analytics.

## 5. Tecnologia

- Flutter, com um único código para Linux e Android. **[PROPOSTA]**
- Banco local SQLite.
- Separar interface, regras do app, armazenamento, sincronização e notificações.
- Antes de implementar notificações, alarmes exatos e login Google, consultar a documentação atual e confirmar o suporte em cada plataforma.

## 6. Visual

O dono do projeto vai personalizar o design depois. Entregue uma interface simples e limpa, em português do Brasil, com cores, fontes e espaçamentos num único arquivo de tema. Não invista em animações nem identidade visual agora.

## 7. Fora da primeira versão

Equipes, tarefas compartilhadas, IA, integração com outros apps, iPhone, Windows, macOS e servidor próprio.

## 8. Ordem de entrega

Entregue uma etapa por vez, com testes, e espere aprovação antes de seguir.

1. Checklist funcionando offline no Linux e no Android.
2. Pomodoro vinculado às tarefas, com histórico.
3. Lembretes e resumos diários.
4. Sincronização criptografada, QR code e recuperação.
5. Perfil, backup e instaladores.

## 9. Pronto quando

- Um lembrete toca no Android com o app fechado, a tela bloqueada e o modo avião ligado.
- Uma tarefa criada no PC aparece no celular em outra rede.
- Mudanças offline nos dois aparelhos se combinam sem perder tarefas.
- O arquivo no Drive não revela nenhum texto das tarefas.
- Um QR code usado ou expirado não vincula outro aparelho.
- O código de recuperação restaura os dados num aparelho novo.
