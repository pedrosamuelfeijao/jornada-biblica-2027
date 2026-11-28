-- Original questions (not copied from NTLH). Drafts require review before production.
insert into public.journey_questions(day,prompt,options,answer,evidence,approved) values
('2027-01-01','Qual é a sequência dos acontecimentos narrados em Gênesis 1–4?',array['Dilúvio, criação, saída do Egito, criação de Eva','Criação, jardim, desobediência, conflito entre Caim e Abel','Jardim, dilúvio, criação, nascimento de Moisés','Conflito entre irmãos, criação, jardim, desobediência'],1,'Gênesis 1–4',false),
('2027-01-01','Qual personagem é apresentado no conflito entre irmãos após a saída do jardim?',array['Noé','Abraão','Caim','José'],2,'Gênesis 4:1–16',false);
insert into public.journey_notes(chapter_id,term,verse,original,transliteration,explanation,edition,source_url,approved) values
(1,'princípio','Gênesis 1:1','בְּרֵאשִׁית','bereshit','Expressão inicial associada a começo ou princípio; a construção gramatical admite discussão. A nota não resolve por si só a interpretação teológica da criação.','WLC','https://github.com/pedrosamuelfeijao/biblia-originais-ai/blob/main/corpus/at/01-genesis.md',false);
