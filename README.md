# Almoxarifado — Quadro de Ferramentas

Aplicação web responsiva para consulta e movimentação de ferramentas do almoxarifado.

## Arquivos
- `index.html`: interface do sistema.
- `supabase-config.js`: URL do projeto Supabase e chave publishable usada pelo navegador.
- `CONFIGURACAO-SUPABASE.txt`: configuração e segurança do Supabase.
- `database/migrations/`: histórico das alterações de RLS e Realtime.

## Hospedagem com GitHub Pages
1. Abra **Settings → Pages** neste repositório.
2. Em **Build and deployment**, escolha **Deploy from a branch**.
3. Selecione a branch `main` e a pasta `/ (root)`.
4. Salve. O GitHub publica automaticamente novos commits.

## Entrada automática
O site não mostra mais a tela de login na entrada. Cada navegador/dispositivo cria uma sessão anônima do Supabase e entra no quadro automaticamente. A sessão fica salva naquele navegador; limpar os dados do navegador ou usar outro dispositivo cria outra sessão.

**Configuração obrigatória no Supabase:** abra **Authentication → Sign In / Providers → Anonymous Sign-Ins** e habilite o acesso anônimo. Sem isso, a entrada automática não consegue criar a sessão. O acesso do administrador continua disponível pelo botão **Admin**.

## Sincronização em tempo real
O navegador usa Supabase Realtime (Postgres Changes) para ouvir alterações em `public.tools` e `public.loans`. O quadro e a tela de ferramentas em campo atualizam quando outro dispositivo registra uma retirada/devolução; ao voltar de uma aba suspensa ou de uma queda de conexão, a tela também consulta os dados atuais.

## Identificação de retiradas
O nome do funcionário é obrigatório em cada retirada e é gravado em `loans.borrower_name`. A política RLS também rejeita registros sem nome.

## Visibilidade e segurança
Este repositório e o site GitHub Pages são públicos. Como a entrada é automática, qualquer pessoa que tenha o endereço do site pode acessar a tela, consultar o inventário e ver as ferramentas em uso e os nomes associados a empréstimos abertos. O histórico antigo completo permanece restrito ao administrador; os registros recém-devolvidos ficam visíveis por até dois minutos para permitir a sincronização do evento. Compartilhe o endereço somente com pessoas autorizadas pela empresa.

A chave no arquivo `supabase-config.js` é uma chave publishable, própria para uso no navegador quando RLS está configurado. Nunca publique uma chave `service_role` ou `secret`.
