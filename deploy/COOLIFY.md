# Jornada 2027 — deploy no Coolify

## Homologação (sem dados reais)
1. Em Projects, crie um recurso Application > Public Repository, ou use GitHub App/deploy key se o repositório for privado.
2. URL: https://github.com/pedrosamuelfeijao/jornada-biblica-2027.git ; branch `main`.
3. Build Pack: Dockerfile; Base Directory: `/`; Dockerfile Location: `/Dockerfile`; porta exposta: `80`.
4. Configure o domínio HTTPS e DNS apontado para a VPS. Clique Deploy. Acesse `/health` e a página inicial. Sem as duas variáveis abaixo, a V2 opera apenas no modo demonstração de 1º de janeiro, com resumos e sem ranking compartilhado.
5. Confira logs e commit em Deployment Logs. Configure webhook GitHub ou GitHub App para auto deploy; a URL de um repositório público sozinha não ativa auto deploy.

## Produção — após homologação
- Crie ou reutilize uma instância Supabase isolada para Jornada (gerenciada ou auto-hospedada separadamente). Não confundir PostgreSQL sozinho com Supabase Auth e Edge Functions.
- Aplique `supabase/migrations/001_reader.sql`, `002_plan.sql`, `003_sample.sql` e `004_daily_quiz_points.sql` na ordem. Revise e teste permissões, autenticação e ranking.
- Configure `SUPABASE_URL` e `SUPABASE_PUBLISHABLE_KEY` (somente chave publishable ou anon) como variáveis de BUILD no Coolify. As duas entram em `config.js`, que é público por design; nunca passe service_role, senha ou chave API.Bible ao frontend.
- Implante a Edge Function `chapter`; configure os segredos `BIBLE_API_KEY` e `NTLH_BIBLE_ID` no ambiente da função, não no Dockerfile. Configure Auth Site URL e redirects para o domínio real.
- Antes de abrir para usuários, obtenha autorização da NTLH, revise perguntas e notas para todos os dias, limite abuso e valide integração, backups e restauração. Veja README e ACEITE.
- Banco e progresso persistem no Supabase; o container Nginx é descartável. Não monte volume sobre `/usr/share/nginx/html`.

Dockerfile preparado para homologação; build real no Docker/Coolify ainda não executado neste ambiente. Testes Node locais aprovados. Referências: https://coolify.io/docs/applications/builds/dockerfile e https://coolify.io/docs/applications/sources/public-repositories

## V3
Leia [docs/V3_LEITURA_E_RANKING.md](../docs/V3_LEITURA_E_RANKING.md) para importar o pacote privado e validar o novo ranking. Não incorporar dados privados na imagem Docker do frontend.
