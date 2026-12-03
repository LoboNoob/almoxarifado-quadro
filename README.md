# Almoxarifado — Quadro de Ferramentas

Aplicação web responsiva para consulta e movimentação de ferramentas do almoxarifado.

## Arquivos
- `index.html`: interface do sistema.
- `supabase-config.js`: URL do projeto Supabase e chave publishable usada pelo navegador.
- `CONFIGURACAO-SUPABASE.txt`: informações de configuração e segurança.

## Hospedar com GitHub Pages
1. Abra **Settings → Pages** neste repositório.
2. Em **Build and deployment**, escolha **Deploy from a branch**.
3. Selecione a branch `main` e a pasta `/ (root)).
4. Salve. O GitHub publicará o conteúdo da raiz do repositório.

## Backend
O sistema usa Supabase Auth e banco de dados. O GitHub Pages hospeda somente os arquivos estáticos; autenticação e dados continuam no Supabase.

## Segurança
A chave no arquivo `supabase-config.js` é uma chave publishable, própria para uso no navegador. As tabelas devem permanecer protegidas por RLS e políticas adequadas. Nunca publique uma chave `service_role` ou uma chave `secret`.
