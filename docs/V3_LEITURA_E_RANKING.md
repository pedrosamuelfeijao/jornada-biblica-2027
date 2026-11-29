# V3 — leitura NTLH e pergunta diária

## Dados preparados (pacote privado entregue ao proprietário)
- 261 dias úteis, 1.189 capítulos, 66 livros; mesma ordem do plan.json, sem feriados removidos.
- PDF fornecido: A_Biblia_na_Linguagem_de_Hoje_-_NTLH.pdf, SBB © 2000, SHA-256 1d29ef16227440869ed365fa1dd8f618a9d9b2e531a3769abc594123bb30e982.
- 261 perguntas autorais (uma por dia), 4 alternativas, 1 resposta correta, referência de capítulo e páginas; posição A/B/C/D equilibrada. Validação estrutural realizada; revisão editorial individual necessária antes de aprovação.
- O PDF não traz numeração regular de versículos e possui falhas de digitalização/repetições; não declarar fidelidade editorial integral nem inventar numeração ou alinhar automaticamente palavras ao original.
- Pacote Jornada_2027_Dados_Privados.zip: leituras_privadas.json, leituras_privadas.sql, perguntas.json, perguntas_privadas.sql, manifesto.json, LEIA-ME.md. Transferir do proprietário ao Codex por meio privado. **Não publicar o texto integral, PDF ou gabarito no GitHub público, frontend, logs ou CDN.** O PDF fornecido não demonstra autorização de redistribuição digital. Usar provedor API.Bible licenciado por padrão; a fonte local exige autorização documentada.
- As perguntas no SQL entram como rascunhos não aprovados. Verificar cada questão com o capítulo e páginas, aprovar individualmente e verificar cobertura. A importação rejeita banco com tentativas existentes; nesse caso preservar histórico e planejar migração explícita.
- Aplicar migrações 001 a 004 em ambiente novo ou somente 004 se 001 a 003 já aplicadas. Conferir 1.189 capítulos. Importar perguntas_privadas.sql no servidor. Se houver autorização expressa para disponibilização compartilhada do texto local, importar leituras_privadas.sql e configurar NTLH_SOURCE=local e NTLH_LOCAL_AUTHORIZED=true exclusivamente na Edge Function chapter. Caso contrário manter API.Bible e configurar licença e ID.

## Ranking
- Uma tentativa pontuada por pessoa/data. Acerto +10, erro -5, bônus +10 em cada múltiplo de cinco acertos consecutivos (5, 10, 15...); sem limite inferior de pontuação. Valores escolhidos inicialmente, ajustáveis em migração futura.
- Sequência contabilizada pela ordem das respostas efetivas, não por datas corridas. Fins de semana e dias sem resposta não zeram; um erro zera. Ler antecipado permanece permitido. Resposta incorreta registra tentativa e deixa o dia não validado; não é possível repetir a pergunta para obter pontuação ou validar artificialmente. Pode avançar a outros dias.
- Ranking ordena pontos decrescentes, empate compartilha posição. Só participantes opt-in. Pontos são calculados no servidor a partir da primeira tentativa de cada dia, inclusive em histórico V2. Não converter automaticamente verificações anteriores em pontos; revisar divergências V2 antes da migração de dados reais.
- RPC de quiz somente após todos os capítulos concluídos, gabarito não exposto. Lock por usuário serializa respostas em dias diferentes. Reenvio da mesma data não duplica pontuação. Tempo e rolagem não garantem atenção.
- Sem Supabase, demo de 01/01 não oferece texto integral nem ranking coletivo.

## Aceite do Codex
1. Executar testes Node, build Docker e testes reais das migrações Supabase em instância de homologação. Verificar permissões e isolamento, gabarito/NTLH local inacessíveis via anon/authenticated REST, acesso apenas pela função autenticada.
2. Testar 5 acertos = 60, 10 = 120; erro após 5 = 55 e sequência zero; novo acerto = 65 e sequência 1; primeiro erro = -5; reenvio e concorrência em dois dispositivos sem duplicação. Testar empate e opt-in.
3. Conferir 261 perguntas e 1.189 capítulos, aprovação humana, autorização NTLH, tratamento de erros e conteúdo fiel ao PDF. Não publicar a versão de produção enquanto esses requisitos não forem satisfeitos. Notas lexicais continuam pendentes de curadoria.
4. Atualizar status do deploy, sem segredos. Seguir CODEX_HANDOFF.md e COOLIFY.md para a VPS.
