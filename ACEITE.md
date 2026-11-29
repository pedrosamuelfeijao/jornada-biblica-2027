# Aceite V2

## Testado localmente
- [x] 261 datas de segunda a sexta; 66 livros; 1.189 capítulos únicos.
- [x] Lógica bloqueia capítulo seguinte sem anterior e quiz antes de todos os capítulos.
- [x] V2: modelo antigo de demonstração testado; V3: validar +10 por acerto, −5 por erro, +10 a cada cinco acertos consecutivos.
- [x] Repetir registro da mesma data não aumenta pontuação no modelo local.
- [x] Sintaxe JavaScript do leitor validada pelo Node.

## Pendente — não publicar sem aceite
- [ ] Licença NTLH e ID da edição confirmados, leitura integral e numeração verificadas.
- [ ] API.Bible, FUMS, atribuição, erros e limites testados com credenciais reais.
- [ ] 261 dias cobertos por exatamente uma pergunta aprovada cada; auditoria de respostas e posição A–D.
- [ ] Notas originais revisadas e ancoradas por versículo/termo, sem falsas equivalências.
- [ ] Testar migrações PostgreSQL/RLS com duas contas, tentativa de editar progresso alheio, gabarito e pontuação, acessos anon e repetição concorrente.
- [ ] Testar UX real no Safari iOS, Chrome Android, desktop, teclado e leitores de tela.
- [ ] Testar registro, e-mail, recuperação de senha, login, saída e persistência em dois dispositivos.
- [ ] Testar fim de capítulo, retomada, capítulo único e dia com muitos capítulos; erro de rede não libera etapa.
- [ ] Testar ranking real por pontos, penalidade, bônus, empates, privacidade, ausência de duplicação e atualização em outros dispositivos.
- [ ] Revisar regras de retenção, exclusão de conta, consentimento e conteúdo licenciado.

- [ ] Testar a migração 004 com banco real, tentativas simultâneas e reenvios; verificar regras em docs/V3_LEITURA_E_RANKING.md.
- [ ] Conferir licença do texto local, proteção do gabarito e integridade do PDF digitalizado.
