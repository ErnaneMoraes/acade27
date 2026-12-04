# Regras do Projeto — Painel de Estudos PCMG 2027

## 1. Regras de UI e Técnicas

- **Arquivo único e autocontido:** `index.html` na raiz (HTML + CSS + JS inline). Sem build.
- **Dependências via CDN (versões exatas):**
  - Tailwind CSS 3.4.17 — `https://cdn.tailwindcss.com/3.4.17`
  - Chart.js 4.4.1 — `https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js`
  - Lucide 0.460.0 — `https://unpkg.com/lucide@0.460.0/dist/umd/lucide.min.js`
  - Supabase JS 2.49.1 — `https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.49.1/dist/umd/supabase.min.js`
  - Fonte Inter (Google Fonts, pesos 400–800)
- **Configuração:** `config.js` (ignorado pelo git) é gerado no deploy com as variáveis `SUPABASE_URL` e `SUPABASE_ANON_KEY` do GitHub. Se ausente, a tela de acesso mostra apenas "Serviço de acesso indisponível" e o painel permanece oculto (não há modo offline sem login). `localStorage` segue como cache do usuário autenticado.
- **Versionamento:** `APP_VERSION` e `APP_LAST_UPDATED` ficam no topo do script e aparecem no badge do cabeçalho, no rodapé do painel autenticado e de forma neutra na tela de acesso.
- **Paleta:** slate (base) + amber (destaque), visual inspirado em polícia.
- **Mobile-first:**
  - `<meta name="viewport" content="width=device-width, initial-scale=1.0">`
  - `overflow-x-hidden` no `body`, grids fluidos.
  - Alvos de toque com `min-h-[44px]` em botões, abas, checkboxes e inputs no mobile; `<input>` e `<select>` usam `text-base sm:text-sm` para evitar zoom automático no iOS/Android.
  - Abas roláveis horizontalmente com `.no-scrollbar` e rótulos curtos em `< 640px`.
  - Gráfico em contêiner `h-72` com `maintainAspectRatio: false`.
  - Modais (`#settings-modal`, `#study-modal`, `#retake-modal`, `#reset-modal`) limitados a `max-h-[92vh]` com cabeçalho fixo e rolagem interna suave.
- **Sem `alert()`, `confirm()` ou `prompt()`:** usar modais e toasts na própria página.
- **`localStorage`** sempre dentro de `try/catch` (estado em `pcmg_2027_study_state_v1` e logs de diagnóstico em `pcmg_2027_diagnostic_logs_v1`).
- **Arquitetura de Cabeçalho, Navegação e Modal de Configurações:** O `<nav>` fica restrito aos módulos centrais de estudo (`Cronograma`, `Edital`, `TAF`, `Erros`, `Treino FGV`). O `<header>` exibe identidade, badge de versão, faixa de KPIs e um botão compacto de engrenagem (`#btn-open-settings`) no canto superior direito com indicador visual de sincronização. Todos os controles de conta, sincronização nuvem, backup/importação JSON, zerar dados e logs de diagnóstico residem dentro de `#settings-modal`.
- **Arquitetura de Banco de Questões e Caderno de Erros:** Todas as questões práticas (diárias em `#study-modal`, treino aleatório oficial em `#panel-treino` e revisões em `#retake-modal`) devem exibir, após a confirmação da resposta, a análise detalhada de todas as 5 alternativas (`A`–`E`) e persistir o progresso (`fgvHistory`, `dayStats`, `errors` com `masteryCount`) via `saveState()` + sincronização debounced (800ms) no Supabase (`public.pcmg_study_progress`).
- **Observabilidade (Logs de Diagnóstico):** Todo erro de Supabase, autenticação, armazenamento ou execução (`window.onerror` / `window.onunhandledrejection`) deve ser registrado via `logEvent(level, source, message, details)` com códigos, detalhes e hints estruturados, persistindo os últimos 100 eventos localmente (fora do `state_json` sincronizado) e mantendo-os inspecionáveis e copiáveis em `#settings-modal`.
- **Delegação de eventos** nas listas dinâmicas (dias, tópicos, erros).
- **Segurança:** texto digitado pelo usuário é escapado antes de ir ao DOM. Nenhum segredo, token ou credencial no código.

## Privacidade e Portão de Autenticação (regra obrigatória)

- Usuário não autenticado vê **exclusivamente** `#auth-screen` (fundo sólido `bg-slate-950`), com `<title>Acesso Restrito</title>`.
- Todo o painel (`header`, `nav`, `main`, `footer`, toast e modais do app) fica dentro de `#app-shell`, que permanece `hidden` até existir sessão válida do Supabase.
- Nenhum botão de "continuar offline" e nenhum texto que revele o assunto ou a finalidade do site (sem PCMG, concurso, estudos, cronograma, sincronização) na tela de acesso. Só se admite uma tag neutra de versão.
- Enquanto `getSession()` roda, a tela mostra apenas um spinner, para o painel nunca "piscar".
- Com sessão válida: esconder `#auth-screen`, exibir `#app-shell`, definir `document.title` completo e chamar `initApp()`.
- No logout ou sem sessão: esconder `#app-shell`, exibir `#auth-screen`, restaurar `document.title = 'Acesso Restrito'`, parar o timer, limpar o cache local e o conteúdo renderizado.
- Aviso: o portão é de interface. A proteção real dos dados é o RLS do Supabase; o HTML publicado é público.

## Changelog

- **v1.6.0** — Incorporadas todas as 70 questões oficiais da prova anterior da PCMG (FGV — Edital 04/2024, Tipo 1 + gabarito definitivo, incluindo Q59 anulada) com explicações detalhadas alternativa por alternativa (`A`–`E`), mapeamento das questões oficiais aos dias do cronograma (`#study-modal`), nova aba **Treino FGV** (sessões aleatórias com filtro de não feitas, cronômetro de ritmo `03:25`, projetor de nota de corte 70 pts + desempate e Raio-X de fraquezas `< 60%`) e **Caderno de Erros** evoluído com repetição espaçada (`Revisar Hoje`), refazer interativo (`#retake-modal`) e domínio em 2 etapas (`0/2` → `1/2` → `2/2 Dominada`).
- **v1.5.0** — Otimização mobile-first completa (`text-base` em inputs no mobile, alvos `min-h-[44px]`, barra de abas `.no-scrollbar` com rótulos compactos, sliders TAF ergonômicos), conversão de **Configurações** de aba para modal (`#settings-modal`) acionado por botão de engrenagem no topo direito do cabeçalho com indicador de sync, e inclusão de conteúdo de estudo, fontes oficiais (no Cronograma e no Edital) e treinador interativo de questões FGV (`#study-modal`) com contagem automática e envio em 1 clique ao Caderno de Erros.
- **v1.4.0** — Correção da sincronização no Supabase (`public.pcmg_study_progress`, `state_json`, `onConflict: 'user_id'`, debounce 800ms), limpeza do cabeçalho com criação da aba **Configurações** (`#panel-configuracoes`) e sistema de Logs de Diagnóstico persistidos (`pcmg_2027_diagnostic_logs_v1`).
- **v1.3.0** — Tela de acesso exclusiva em tela cheia, título neutro antes do login, remoção do botão offline e do vazamento de conteúdo ao fundo.
- **v1.2.1** — Modal de login abre ao carregar.
- **v1.2.0** — Login e sincronização com Supabase.
- **v1.1.0** — Versão visível na página e carregamento seguro do `config.js`.

## Fluxo de Entrega e Notificação Obrigatória

- Ao final de cada tarefa: `git commit`, `git push` na `main` e deploy (o push dispara o workflow `deploy.yml`).
- **Notificação obrigatória via Telegram ao concluir cada tarefa/prompt:** executar em PowerShell:
  `curl.exe -4 -s -G "https://api.telegram.org/bot$env:TELEGRAM_BOT_TOKEN/sendMessage" --data-urlencode "chat_id=1035334865" --data-urlencode "text=..."`
  lendo `$env:TELEGRAM_BOT_TOKEN` exclusivamente da variável de ambiente local (NUNCA hardcodear o token em nenhum arquivo ou commit) e contendo um resumo breve em `pt-BR` das alterações realizadas (incluindo o `APP_VERSION` atualizado).

## 2. Funcionalidades e Regras de Negócio

### Contexto e Perfil
- Concurso PCMG 2027, **Investigador de Polícia I**, com **2.403 vagas previstas**.
- Meta de **1h/dia** na regra **40/20** (40 min de teoria/lei seca + 20 min de questões).
- Perfil: graduado em Sistemas de Informação, então Informática e RLM ficam em manutenção e o foco vai para Direito, Português, Lei Orgânica e matérias forenses.

### KPIs
- Dias concluídos (0/28).
- Progresso do edital verticalizado (tópicos concluídos).
- Percentual de acerto em questões (acertos ÷ feitas).
- Status do TAF ao vivo (APTO/INAPTO e pontos).

### Cronograma (Metas 1–4)
- Ciclo de 28 dias (segunda a domingo), em 4 semanas.
- Timer 40/20 com presets de 40, 20, 30 e 60 minutos, e beep via Web Audio ao terminar.
- Contadores de questões feitas e acertos por dia.

### Edital Verticalizado
- 12 disciplinas, 70 questões, mínimo de 35 pontos (base: Edital 04/2024, FGV).
- Tags de estratégia: *Ataque Máximo*, *Base + Lei Seca*, *Forense & DH*, *Manutenção (SI)*.
- Busca por texto, filtro por estratégia e gráfico de barras (Chart.js).

### Simulador TAF (Anexo III)
- Alternância Masculino/Feminino.
- Tabelas de pontuação exatas para Flexão 60s, Corrida 50m, Impulsão Horizontal e Cooper 12 min.
- **APTO** exige no mínimo **2 pontos em cada teste** e **60 pontos no total** (máximo 100).

### Conta e Sincronização (Supabase, opcional)
- Login e cadastro por e-mail/senha na tela de acesso exclusiva (`#auth-screen`); não existe botão de acesso offline.
- O progresso inteiro vai para a tabela `public.pcmg_study_progress` com colunas `user_id`, `state_json` e `updated_at`, usando `.upsert(..., { onConflict: 'user_id' })` com debounce de 800ms (RLS ativo; SQL em `supabase/schema.sql`).
- Regra de conflito: vence o estado com `lastModified` (ISO) / `updatedAt` mais recente. `localStorage` continua como cache local.
- Nunca usar a chave `service_role` no front-end.

### Caderno de Erros e Backup
- Adicionar, filtrar por disciplina e excluir anotações.
- Exportar e importar JSON (com validação) e zerar dados com modal de confirmação.
