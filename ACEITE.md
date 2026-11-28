# Aceite V2

## Testado localmente
- [x] 261 datas de segunda a sexta; 66 livros; 1.189 capítulos únicos.
- [x] Lógica bloqueia capítulo seguinte sem anterior e quiz antes de todos os capítulos.
- [x] Resposta incorreta vale zero e correta credita o dia inteiro no modelo de demonstração.
- [x] Repetir registro da mesma data não aumenta pontuação no modelo local.
- [x] Sintaxe JavaScript do leitor validada pelo Node.

## Pendente — não publicar sem aceite
- [ ] Licença NTLH e ID da edição confirmados, leitura integral e numeração verificadas.
- [ ] API.Bible, FUMS, atribuição, erros e limites testados com credenciais reais.
- [ ] 261 dias cobertos por no mínimo 3 perguntas aprovadas cada; auditoria de respostas.
- [ ] Notas originais revisadas e ancoradas por versículo/termo, sem falsas equivalências.
- [ ] Testar migrações PostgreSQL/RLS com duas contas, tentativa de editar progresso alheio, gabarito e pontuação, acessos anon e repetição concorrente.
- [ ] Testar UX real no Safari iOS, Chrome Android, desktop, teclado e leitores de tela.
- [ ] Testar registro, e-mail, recuperação de senha, login, saída e persistência em dois dispositivos.
- [ ] Testar fim de capítulo, retomada, capítulo único e dia com muitos capítulos; erro de rede não libera etapa.
- [ ] Testar ranking real, empates, privacidade, ausência de duplicação e atualização em outros dispositivos.
- [ ] Revisar regras de retenção, exclusão de conta, consentimento e conteúdo licenciado.
