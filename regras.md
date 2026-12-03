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
  - Alvos de toque com `min-h-[44px]` em botões, abas e inputs no mobile.
  - Abas roláveis horizontalmente em telas `< 640px`.
  - Gráfico em contêiner `h-72` com `maintainAspectRatio: false`.
  - Modal e toast se ajustam a telas pequenas.
- **Sem `alert()`, `confirm()` ou `prompt()`:** usar modais e toasts na própria página.
- **`localStorage`** sempre dentro de `try/catch` (estado em `pcmg_2027_study_state_v1` e logs de diagnóstico em `pcmg_2027_diagnostic_logs_v1`).
- **Arquitetura de Cabeçalho e Configurações:** O `<header>` fica dedicado exclusivamente à identidade do painel, badge de versão e faixa de KPIs. Todos os controles de conta, status/forçar sincronização, backup/importação JSON, zerar dados e logs de diagnóstico residem na aba **Configurações** (`#panel-configuracoes`).
- **Observabilidade (Logs de Diagnóstico):** Todo erro de Supabase, autenticação, armazenamento ou execução (`window.onerror` / `window.onunhandledrejection`) deve ser registrado via `logEvent(level, source, message, details)` com códigos, detalhes e hints estruturados, persistindo os últimos 100 eventos localmente (fora do `state_json` sincronizado) e mantendo-os inspecionáveis e copiáveis em **Configurações**.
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

- **v1.4.0** — Correção da sincronização no Supabase (`public.pcmg_study_progress`, `state_json`, `onConflict: 'user_id'`, debounce 800ms), limpeza do cabeçalho com criação da aba **Configurações** (`#panel-configuracoes`) e sistema de Logs de Diagnóstico persistidos (`pcmg_2027_diagnostic_logs_v1`).
- **v1.3.0** — Tela de acesso exclusiva em tela cheia, título neutro antes do login, remoção do botão offline e do vazamento de conteúdo ao fundo.
- **v1.2.1** — Modal de login abre ao carregar.
- **v1.2.0** — Login e sincronização com Supabase.
- **v1.1.0** — Versão visível na página e carregamento seguro do `config.js`.

## Fluxo de Entrega

- Ao final de cada tarefa: `git commit`, `git push` na `main` e deploy (o push dispara o workflow `deploy.yml`).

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
