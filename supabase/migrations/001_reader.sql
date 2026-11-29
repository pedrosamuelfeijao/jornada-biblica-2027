-- New v2 tables; keep old progress separate until explicit migration policy.
create table public.journey_chapters(day date not null, ordinal int not null check(ordinal>0), chapter_id int unique not null, api_id text not null, primary key(day,ordinal));
create table public.journey_profiles(user_id uuid primary key references auth.users on delete cascade, nickname text not null check(char_length(nickname) between 1 and 60), visible boolean not null default false);
create table public.journey_steps(user_id uuid references auth.users on delete cascade, day date, ordinal int, opened_at timestamptz not null default now(), finished_at timestamptz, primary key(user_id,day,ordinal), foreign key(day,ordinal) references public.journey_chapters);
create table public.journey_questions(id bigint generated always as identity primary key, day date not null, prompt text not null, options text[] not null check(cardinality(options)=4), answer int not null check(answer between 0 and 3), evidence text not null, approved boolean not null default false);
create table public.journey_attempts(user_id uuid references auth.users on delete cascade, day date, question_id bigint references public.journey_questions, attempted_at timestamptz default now(), correct boolean not null, primary key(user_id,day,question_id));
create table public.journey_verified(user_id uuid references auth.users on delete cascade, day date, verified_at timestamptz default now(), primary key(user_id,day));
create table public.journey_notes(chapter_id int references public.journey_chapters(chapter_id), term text, verse text not null, original text not null, transliteration text, explanation text not null, edition text not null, source_url text not null, approved boolean not null default false, primary key(chapter_id,term,verse));
alter table public.journey_chapters enable row level security; alter table public.journey_profiles enable row level security; alter table public.journey_steps enable row level security; alter table public.journey_questions enable row level security; alter table public.journey_attempts enable row level security; alter table public.journey_verified enable row level security; alter table public.journey_notes enable row level security;
create policy own_profile on public.journey_profiles for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy own_steps on public.journey_steps for select to authenticated using(user_id=auth.uid());
create policy own_verified on public.journey_verified for select to authenticated using(user_id=auth.uid());
create policy own_attempts on public.journey_attempts for select to authenticated using(user_id=auth.uid());
create policy visible_notes on public.journey_notes for select to authenticated using(approved);
revoke all on public.journey_questions from anon,authenticated;
revoke insert,update,delete on public.journey_steps,public.journey_verified,public.journey_attempts from anon,authenticated;
grant select on public.journey_steps,public.journey_verified,public.journey_attempts,public.journey_notes to authenticated;
grant select,insert,update on public.journey_profiles to authenticated;
-- Called by the chapter Edge Function, only after actual content returned by provider.
create function public.journey_open(p_user uuid,p_day date,p_ordinal int) returns void language plpgsql security definer set search_path='' as $$ begin
 if p_ordinal>1 and not exists(select 1 from public.journey_steps where user_id=p_user and day=p_day and ordinal=p_ordinal-1 and finished_at is not null) then raise exception 'Capítulo anterior pendente'; end if;
 insert into public.journey_steps(user_id,day,ordinal) values(p_user,p_day,p_ordinal) on conflict do nothing;
end $$;
revoke all on function public.journey_open(uuid,date,int) from public,anon,authenticated; grant execute on function public.journey_open(uuid,date,int) to service_role;
create function public.journey_finish(p_day date,p_ordinal int) returns void language plpgsql security definer set search_path='' as $$ begin
 if auth.uid() is null then raise exception 'Entre na conta'; end if;
 update public.journey_steps set finished_at=coalesce(finished_at,now()) where user_id=auth.uid() and day=p_day and ordinal=p_ordinal and opened_at<=now()-interval '10 seconds';
 if not found then raise exception 'Abra o capítulo e aguarde a leitura'; end if;
end $$;
create function public.journey_quiz(p_day date) returns jsonb language plpgsql security definer set search_path='' as $$ declare q public.journey_questions%rowtype; begin
 if auth.uid() is null then raise exception 'Entre na conta'; end if;
 if not exists(select 1 from public.journey_chapters where day=p_day) or exists(select 1 from public.journey_chapters c where c.day=p_day and not exists(select 1 from public.journey_steps s where s.user_id=auth.uid() and s.day=c.day and s.ordinal=c.ordinal and s.finished_at is not null)) then raise exception 'Conclua todos os capítulos'; end if;
 select * into q from public.journey_questions x where x.day=p_day and x.approved and not exists(select 1 from public.journey_attempts a where a.user_id=auth.uid() and a.day=p_day and a.question_id=x.id) order by id limit 1;
 if not found then raise exception 'Sem questão inédita revisada disponível'; end if;
 return jsonb_build_object('id',q.id,'prompt',q.prompt,'options',q.options);
end $$;
create function public.journey_answer(p_day date,p_question bigint,p_choice int) returns jsonb language plpgsql security definer set search_path='' as $$ declare q public.journey_questions%rowtype; ok boolean; begin
 if auth.uid() is null or p_choice not between 0 and 3 or p_choice is null then raise exception 'Resposta inválida'; end if;
 perform pg_advisory_xact_lock(hashtextextended(auth.uid()::text||p_day::text,0));
 if exists(select 1 from public.journey_verified where user_id=auth.uid() and day=p_day) then return jsonb_build_object('correct',true,'alreadyVerified',true); end if;
 if (public.journey_quiz(p_day)->>'id')::bigint<>p_question then raise exception 'Questão indisponível'; end if;
 select * into strict q from public.journey_questions where id=p_question and day=p_day and approved;
 ok:=p_choice=q.answer;
 insert into public.journey_attempts(user_id,day,question_id,correct) values(auth.uid(),p_day,p_question,ok);
 if ok then insert into public.journey_verified(user_id,day) values(auth.uid(),p_day) on conflict do nothing; end if;
 return jsonb_build_object('correct',ok,'evidence',case when ok then q.evidence else null end);
end $$;
create function public.journey_ranking() returns table(position bigint,nickname text,chapters bigint,days bigint) language sql stable security definer set search_path='' as $$ select rank() over(order by count(c.chapter_id) desc),p.nickname,count(c.chapter_id),count(distinct v.day) from public.journey_profiles p left join public.journey_verified v on v.user_id=p.user_id left join public.journey_chapters c on c.day=v.day where p.visible and auth.uid() is not null group by p.user_id,p.nickname order by 1,2 $$;
revoke all on function public.journey_finish(date,int),public.journey_quiz(date),public.journey_answer(date,bigint,int),public.journey_ranking() from public,anon;
grant execute on function public.journey_finish(date,int),public.journey_quiz(date),public.journey_answer(date,bigint,int),public.journey_ranking() to authenticated;
