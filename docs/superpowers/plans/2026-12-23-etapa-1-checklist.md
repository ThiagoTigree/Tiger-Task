# Etapa 1: Checklist offline - Plano de implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Uma checklist que funciona offline e que o dono do projeto consegue abrir e usar o quanto antes.

**Architecture:** Um projeto Flutter na raiz do repositório. A tela conversa com a interface `TaskRepository`, e a implementação usa Drift (SQLite no PC e no Android, armazenamento do navegador na web). A versão web é a primeira a ser mostrada, porque não depende de pacotes do sistema.

**Tech Stack:** Flutter 3.50.4, Drift, flutter_test.

**Spec:** `docs/PROMPT.md`

## Global Constraints

- Custo zero: sem servidor próprio, serviço pago ou conta paga da Apple.
- Um único código para Linux, Windows, Android e web.
- Só o título é obrigatório. Descrição, data, horário e estimativa de pomodoros são opcionais.
- O app não traz, não sugere e não cria tarefas.
- Textos em português do Brasil.
- Cores, fontes e espaçamentos só em `lib/theme/app_theme.dart`. Sem animações ou identidade visual agora.
- Não registrar conteúdo de tarefas em logs. Sem analytics.
- Não fazer commit, push nem criar branch. O dono do projeto commita.
- Ferramentas em `/home/tigre/Tiger-Task-Ferramentas`. Antes de usar: `source /home/tigre/Tiger-Task-Ferramentas/ativar.sh`.

## Review Focus

- Título só com espaços: não salva e mostra "Digite um título" (Tarefa 2).
- Fechar e abrir o app: as tarefas continuam lá (Tarefa 1).
- Horário sem data: usa a data de hoje (Tarefa 2).
- Título muito longo em tela de celular: quebra a linha sem estourar o layout (Tarefa 2).
- Vírgula, ponto e vírgula, quebra de linha ou emoji no título: o arquivo de calendário continua válido (Tarefa 3).

---

### Tarefa 1: Projeto e armazenamento

**Files:**
- Create: projeto Flutter `tiger_task` na raiz (plataformas linux, windows, android, web), preservando `README.md` e `docs/`
- Create: `lib/tasks/task.dart`, `lib/tasks/task_repository.dart`, `lib/tasks/drift_task_repository.dart`
- Test: `test/tasks/drift_task_repository_test.dart`

**Interfaces:**
- Produces:
  - `Task({required String id, required String title, String description, DateTime? dueDate, bool hasTime, int? estimatedPomodoros, required DateTime createdAt, required DateTime updatedAt, DateTime? completedAt})`, com `bool get isDone`
  - `abstract interface class TaskRepository { Stream<List<Task>> watchAll(); Future<void> save(Task task); Future<void> setDone(String id, bool done); Future<void> delete(String id); }`
  - `DriftTaskRepository(QueryExecutor executor)`
- Exclusão marca `deletedAt` em vez de apagar a linha, porque a etapa 4 precisa sincronizar exclusões. `watchAll` não devolve excluídas.
- `id` é UUID v4, para aparelhos diferentes não gerarem o mesmo.

- [ ] **Passo 1:** Criar o projeto e confirmar que o `README.md` não mudou.
- [ ] **Passo 2:** Escrever os testes, com banco em arquivo temporário:
  - `salva e devolve todos os campos`
  - `tarefas continuam após reabrir o banco`
  - `concluir preenche completedAt e reabrir limpa`
  - `excluída não aparece em watchAll`
  - `salvar com id existente atualiza em vez de duplicar`
- [ ] **Passo 3:** Rodar `flutter test test/tasks`. Esperado: falha por falta das classes.
- [ ] **Passo 4:** Implementar as interfaces acima.
- [ ] **Passo 5:** Rodar de novo. Esperado: todos passam.

### Tarefa 2: Tela da checklist

**Files:**
- Create: `lib/theme/app_theme.dart`, `lib/app.dart`, `lib/tasks/checklist_page.dart`, `lib/tasks/task_form.dart`
- Modify: `lib/main.dart`
- Test: `test/tasks/checklist_page_test.dart`

**Interfaces:**
- Consumes: `Task` e `TaskRepository` da Tarefa 1.
- Produces: `TigerTaskApp({required TaskRepository repository})`, `ChecklistPage({required TaskRepository repository})`, `Future<Task?> showTaskForm(BuildContext context, {Task? initial})`.
- Pendentes primeiro, por data e horário, com as sem data no fim. Concluídas numa seção "Concluídas".
- Lista vazia mostra "Nenhuma tarefa ainda" e o botão "Nova tarefa".
- Excluir mostra "Tarefa excluída" com "Desfazer".

- [ ] **Passo 1:** Escrever os testes de tela, com um repositório em memória:
  - `cria tarefa só com título`
  - `título só com espaços mostra "Digite um título" e não salva`
  - `horário sem data usa a data de hoje`
  - `marcar move para Concluídas e desmarcar volta`
  - `editar altera a tarefa existente`
  - `excluir e desfazer restaura a tarefa`
  - `título de 300 caracteres não estoura em 320x640`
- [ ] **Passo 2:** Rodar `flutter test`. Esperado: falha por falta das telas.
- [ ] **Passo 3:** Implementar as telas.
- [ ] **Passo 4:** Rodar `flutter test` e `flutter analyze`. Esperado: tudo passa, sem avisos.
- [ ] **Passo 5:** Rodar a versão web, criar uma tarefa, recarregar a página e confirmar que ela continua lá.
- [ ] **Passo 6: PARADA.** Mostrar o app ao dono do projeto e ajustar o que ele pedir.

### Tarefa 3: iPhone

**Files:**
- Create: `lib/calendar/ics.dart`, `lib/calendar/open_calendar.dart` (com versão web e versão vazia para as outras plataformas), `lib/install/ios_install_hint.dart`, `.github/workflows/pages.yml`
- Modify: `web/index.html`, `web/manifest.json`, `lib/tasks/checklist_page.dart`
- Test: `test/calendar/ics_test.dart`

**Interfaces:**
- Consumes: `Task`.
- Produces: `String buildIcs(Task task, {required DateTime now})`, `Future<void> openInCalendar(String ics)`.
- O botão "Lembrar no iPhone" aparece só no iPhone e só em tarefa com horário.
- A publicação usa `--base-href /Tiger-Task/`.
- Confirmar que o app abre offline. Se a versão do Flutter não gerar um service worker que guarde os arquivos, criar um próprio.

- [ ] **Passo 1:** Escrever os testes de `buildIcs`:
  - `gera VEVENT com UID da tarefa e VALARM no horário`
  - `escapa vírgula, ponto e vírgula, barra e quebra de linha`
  - `quebra linhas acima de 75 bytes sem cortar emoji`
  - `tarefa sem horário lança ArgumentError`
- [ ] **Passo 2:** Rodar, ver falhar, implementar e ver passar.
- [ ] **Passo 3:** Adicionar as instruções de Tela de Início e o workflow do Pages.
- [ ] **Passo 4: PARADA.** O dono do projeto commita, publica e testa no iPhone 17e: instalar, usar em modo avião e receber o alerta do Calendário com o app fechado.

### Tarefa 4: Linux, Windows e Android

**Files:**
- Create: `.github/workflows/windows.yml`
- Modify: `README.md` (como baixar e rodar)

- [ ] **Passo 1:** Com os pacotes do Fedora instalados, rodar `flutter build linux --release`, abrir o app e repetir o teste de criar, fechar e reabrir.
- [ ] **Passo 2:** Criar o workflow que roda os testes e `flutter build windows --release` e guarda o resultado para download.
- [ ] **Passo 3:** Instalar JDK e Android SDK na pasta de ferramentas, com as licenças aceitas pelo dono do projeto, e rodar `flutter build apk --release`.
- [ ] **Passo 4: PARADA.** O dono do projeto testa num PC Windows e num Android reais. Até lá, essas versões constam como geradas, mas não testadas.
