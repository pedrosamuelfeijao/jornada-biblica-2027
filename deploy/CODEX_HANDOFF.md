# Atualização V3 obrigatória

Leia também [docs/V3_LEITURA_E_RANKING.md](../docs/V3_LEITURA_E_RANKING.md). Ele substitui as regras V2 de ranking e 783 perguntas. Aplique a migração 004, solicite ao proprietário o pacote privado entregue nesta conversa, faça revisão das 261 questões e teste o ranking por pontos. Não copie o pacote para o GitHub público. Demo inicial continua permitida; produção depende de licença, curadoria e aceite.

# Handoff Codex — implantação da Jornada Bíblica 2027

## Objetivo e autorização
Implantar a versão de demonstração da branch main na VPS que já utiliza Coolify. Não usar Lovable. Não alterar outros serviços, proxy global, firewall, bancos ou volumes existentes. Não apagar recursos nem sobrescrever dados. Produção com usuários reais fica bloqueada até os critérios de ACEITE.md. Se faltar acesso ou domínio, solicitar ao proprietário apenas o necessário; nunca pedir que publique chaves privadas ou segredos no GitHub.

## 1. Inspeção e build
- Repositório: https://github.com/pedrosamuelfeijao/jornada-biblica-2027.git
- Clonar em diretório de trabalho separado (ou usar checkout existente limpo), confirmar branch main e registrar SHA via git rev-parse HEAD.
- Ler README.md, ACEITE.md, deploy/COOLIFY.md e Dockerfile. Executar node test.mjs e node --input-type=module --check < app.js (Node 22 recomendado).
- Se Docker disponível, construir imagem de teste com `docker build -t jornada-biblica:homologacao .`. Não usar credenciais nessa etapa. Opcionalmente testar container isolado em porta local livre, sem expor diretamente à internet; remover somente o container de teste ao final. Validar /health (HTTP 200, corpo ok), /, /app.js, /logic.mjs e /plan.js.
- Não executar docker system prune, compose down de projetos existentes ou reiniciar serviços compartilhados.

## 2. Deploy via Coolify
- Inspecionar a instalação existente, capacidade de CPU/RAM/disco, domínios e projetos, sem alterações destrutivas. Criar recurso Application dedicado (projeto Jornada Bíblica, ambiente homologação) usando a integração GitHub ou Public Repository, branch main, build pack Dockerfile, base /, Dockerfile /Dockerfile, porta interna 80.
- Se houver API Coolify autorizada, usar token já provisionado e mantido no ambiente seguro do operador; caso contrário usar UI com o proprietário. Acesso SSH à VPS não implica automaticamente acesso à API/UI do Coolify. Não extrair tokens ou segredos de aplicações existentes.
- Deixar SUPABASE_URL e SUPABASE_PUBLISHABLE_KEY ambas vazias para a primeira homologação. Selecionar domínio fornecido pelo proprietário ou URL temporária do Coolify; confirmar DNS e HTTPS antes de divulgar. Não presumir um domínio de outro projeto.
- Configurar health check /health, disparar deploy, verificar logs, SHA, status healthy e HTTPS. Configurar webhook/auto deploy apenas para este app se autorizado e testar; não criar workflows de CI a cada commit por padrão.
- Validar pelo navegador móvel: calendário 2027, leitura sequencial de Gênesis 1–4 em resumos de demonstração, pergunta bloqueada antes do último capítulo, resposta incorreta sem ponto, resposta correta sem duplicação, navegação, aviso de demo e ausência de ranking coletivo fictício. Não criar contas reais neste modo.
- Entregar URL de homologação, SHA implantado, horário, resultado de testes, logs relevantes sanitizados e procedimento de rollback. Para rollback, usar deploy anterior saudável ou redeploy de SHA anterior; não reverter banco/volumes automaticamente.

## 3. Preparar integração futura (não liberar produção ainda)
- Usar projeto Supabase separado para Jornada, sem tocar bancos existentes. Configurar Auth, e-mail e redirects para o domínio; aplicar migrações em ambiente novo de teste após revisar histórico. Não reaplicar migrações cegamente em banco existente. Conferir assinatura de journey_finish(date,int) e permissões.
- Configurar somente URL e chave publishable/anon como BUILD args públicos no Coolify. Chaves service_role, BIBLE_API_KEY e outros segredos pertencem ao backend/Supabase, nunca ao frontend, commits, logs ou argumentos de build.
- Publicar Edge Function chapter em Supabase com autenticação e rate limit; restringir CORS. Testar com credenciais legítimas e confirmar edição NTLH e termos de uso antes de consumir texto. Não importar NTLH de fonte não autorizada nem trocar tradução silenciosamente.
- Preparar perguntas autorais (mínimo 3 por dia: 783), notas com âncoras e revisão usando https://github.com/pedrosamuelfeijao/biblia-originais-ai e skills/exegese-biblica/SKILL.md. Não aprovar conteúdo de exemplo como se fosse banco completo.
- Testar migrações, RLS, duas contas isoladas, gabarito inacessível ao cliente, autenticação/recuperação, ranking real, idempotência, privacidade, backups e restauração, conforme ACEITE.md. Não migrar marcações antigas como leitura verificada.
- Cronograma preservado: 261 dias de segunda a sexta, 66 livros e 1.189 capítulos únicos. Não reordenar ou recalcular sem autorização. Feriados de segunda a sexta são dias de leitura; fim de semana livre para recuperação.
- As verificações de abertura, tempo, rolagem e quiz são sinais de conclusão, não prova de atenção. Não prometer certificação infalível.

## Status e limites
A versão atual contém demonstração de apenas 01/01, dois rascunhos de perguntas e uma nota de exemplo; não contém NTLH integral, banco completo de perguntas ou ranking coletivo operacional sem Supabase. Dockerfile e documentação existem; build real, migrações e deploy precisam ser validados pelo Codex. Não tratar homologação como produto final. Não publicar credenciais ou dados de participantes; repositório público.

## Registro de execução
Ao concluir, atualizar docs/STATUS_DEPLOY.md (sem segredos), registrando etapas realizadas, bloqueadores, configuração não sensível, resultados e link. Commit/push apenas alterações justificadas, sem alterar o cronograma nem apagar histórico. Se houver falha, registrar evidência e parar antes de mudanças arriscadas.
