-- V3: uma tentativa pontuada por data, bônus por sequência de acertos.
-- Preserve tentativas V2; use a primeira tentativa de cada dia para a nova pontuação.
BEGIN;
ALTER TABLE public.journey_chapters ADD CONSTRAINT journey_chapters_api_id_unique UNIQUE(api_id);
CREATE TABLE public.journey_local_texts (
 api_id text primary key references public.journey_chapters(api_id) DEFERRABLE INITIALLY IMMEDIATE,
 content text not null check(length(trim(content))>0),
 pdf_start integer not null check(pdf_start>0),
 pdf_end integer not null check(pdf_end>=pdf_start)
);
ALTER TABLE public.journey_local_texts ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.journey_local_texts FROM public,anon,authenticated;
GRANT SELECT,INSERT,UPDATE,DELETE ON public.journey_local_texts TO service_role;

CREATE FUNCTION public.journey_points(p_user uuid)
RETURNS TABLE(points bigint, streak bigint, correct_days bigint, wrong_days bigint)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path='' AS $$
WITH firsts AS (
 SELECT DISTINCT ON (day) day,correct,attempted_at,question_id
 FROM public.journey_attempts WHERE user_id=p_user ORDER BY day,attempted_at,question_id
), groups AS (
 SELECT *,sum(CASE WHEN correct THEN 0 ELSE 1 END) OVER(ORDER BY attempted_at,day,question_id ROWS UNBOUNDED PRECEDING) AS grp
 FROM firsts
), runs AS (
 SELECT grp,count(*) FILTER(WHERE correct) AS n FROM groups GROUP BY grp
)
SELECT
 10*count(*) FILTER(WHERE correct)-5*count(*) FILTER(WHERE NOT correct)
 +10*coalesce((SELECT sum(n/5) FROM runs),0)::bigint,
 coalesce((SELECT n FROM runs ORDER BY grp DESC LIMIT 1),0),
 count(*) FILTER(WHERE correct),count(*) FILTER(WHERE NOT correct)
FROM firsts
$$;
REVOKE ALL ON FUNCTION public.journey_points(uuid) FROM public,anon,authenticated;
CREATE FUNCTION public.journey_my_score()
RETURNS TABLE(points bigint,streak bigint,correct_days bigint,wrong_days bigint)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path='' AS $$
 SELECT * FROM public.journey_points(auth.uid()) WHERE auth.uid() IS NOT NULL
$$;
REVOKE ALL ON FUNCTION public.journey_my_score() FROM public,anon;
GRANT EXECUTE ON FUNCTION public.journey_my_score() TO authenticated;

CREATE OR REPLACE FUNCTION public.journey_quiz(p_day date) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE q public.journey_questions%rowtype;
BEGIN
 IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Entre na conta'; END IF;
 IF EXISTS(SELECT 1 FROM public.journey_attempts WHERE user_id=auth.uid() AND day=p_day) THEN RAISE EXCEPTION 'Pergunta já respondida'; END IF;
 IF NOT EXISTS(SELECT 1 FROM public.journey_chapters WHERE day=p_day) OR EXISTS(
 SELECT 1 FROM public.journey_chapters c WHERE c.day=p_day AND NOT EXISTS(
 SELECT 1 FROM public.journey_steps s WHERE s.user_id=auth.uid() AND s.day=c.day AND s.ordinal=c.ordinal AND s.finished_at IS NOT NULL))
 THEN RAISE EXCEPTION 'Conclua todos os capítulos'; END IF;
 SELECT * INTO q FROM public.journey_questions x WHERE x.day=p_day AND x.approved ORDER BY id LIMIT 1;
 IF NOT FOUND THEN RAISE EXCEPTION 'Pergunta ainda não revisada'; END IF;
 RETURN jsonb_build_object('id',q.id,'prompt',q.prompt,'options',q.options);
END $$;
CREATE OR REPLACE FUNCTION public.journey_answer(p_day date,p_question bigint,p_choice int) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE q public.journey_questions%rowtype; ok boolean; existing boolean; before_points bigint; after_points bigint; streak_now bigint;
BEGIN
 IF auth.uid() IS NULL OR p_choice IS NULL OR p_choice NOT BETWEEN 0 AND 3 THEN RAISE EXCEPTION 'Resposta inválida'; END IF;
 -- Serialize all scoring for a user, even across different days.
 PERFORM pg_advisory_xact_lock(hashtextextended(auth.uid()::text,0));
 SELECT correct INTO existing FROM public.journey_attempts WHERE user_id=auth.uid() AND day=p_day ORDER BY attempted_at,question_id LIMIT 1;
 IF FOUND THEN RETURN jsonb_build_object('correct',existing,'alreadyAnswered',true,'delta',0); END IF;
 IF (public.journey_quiz(p_day)->>'id')::bigint<>p_question THEN RAISE EXCEPTION 'Questão indisponível'; END IF;
 SELECT * INTO STRICT q FROM public.journey_questions WHERE id=p_question AND day=p_day AND approved;
 SELECT points INTO before_points FROM public.journey_points(auth.uid());
 ok:=p_choice=q.answer;
 INSERT INTO public.journey_attempts(user_id,day,question_id,attempted_at,correct) VALUES(auth.uid(),p_day,p_question,clock_timestamp(),ok);
 IF ok THEN INSERT INTO public.journey_verified(user_id,day) VALUES(auth.uid(),p_day) ON CONFLICT DO NOTHING; END IF;
 SELECT points,streak INTO after_points,streak_now FROM public.journey_points(auth.uid());
 RETURN jsonb_build_object('correct',ok,'delta',after_points-before_points,'points',after_points,'streak',streak_now,'evidence',q.evidence);
END $$;
DROP FUNCTION public.journey_ranking();
CREATE FUNCTION public.journey_ranking()
RETURNS TABLE(position bigint,nickname text,chapters bigint,days bigint,points bigint,streak bigint)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path='' AS $$
 SELECT rank() OVER(ORDER BY s.points DESC),p.nickname,
 (SELECT count(*) FROM public.journey_verified v JOIN public.journey_chapters c ON c.day=v.day WHERE v.user_id=p.user_id),
 s.correct_days,s.points,s.streak
 FROM public.journey_profiles p CROSS JOIN LATERAL public.journey_points(p.user_id) s
 WHERE p.visible AND auth.uid() IS NOT NULL ORDER BY 1,2
$$;
REVOKE ALL ON FUNCTION public.journey_ranking() FROM public,anon;
GRANT EXECUTE ON FUNCTION public.journey_ranking() TO authenticated;
COMMIT;
