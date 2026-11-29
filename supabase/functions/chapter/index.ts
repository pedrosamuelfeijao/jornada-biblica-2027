import { createClient } from 'npm:@supabase/supabase-js@2';
const cors={'Access-Control-Allow-Origin':'*','Access-Control-Allow-Headers':'authorization, x-client-info, apikey, content-type','Access-Control-Allow-Methods':'POST, OPTIONS'};
const out=(body:unknown,status=200)=>Response.json(body,{status,headers:{...cors,'Cache-Control':'no-store'}});
Deno.serve(async(req)=>{
 if(req.method==='OPTIONS') return new Response('ok',{headers:cors});
 if(req.method!=='POST') return out({error:'Método não permitido'},405);
 try{
 const url=Deno.env.get('SUPABASE_URL')!, key=Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, api=Deno.env.get('BIBLE_API_KEY'), bible=Deno.env.get('NTLH_BIBLE_ID');
 const db=createClient(url,key,{auth:{persistSession:false}});
 const token=req.headers.get('Authorization')?.replace(/^Bearer /i,''); if(!token)return out({error:'Entre na conta'},401);
 const {data:{user},error:authError}=await db.auth.getUser(token); if(authError||!user)return out({error:'Sessão inválida'},401);
 const {day,ordinal}=await req.json(); if(typeof day!=='string'||!/^2027-\d\d-\d\d$/.test(day)||!Number.isInteger(ordinal)||ordinal<1)return out({error:'Leitura inválida'},400);
 const {data:c,error}=await db.from('journey_chapters').select('api_id,chapter_id').eq('day',day).eq('ordinal',ordinal).single(); if(error||!c)return out({error:'Capítulo inexistente'},404);
 if(ordinal>1){const {data:prev}=await db.from('journey_steps').select('finished_at').eq('user_id',user.id).eq('day',day).eq('ordinal',ordinal-1).maybeSingle(); if(!prev?.finished_at)return out({error:'Capítulo anterior pendente'},409);}
 let reading:{content:string;reference:string;copyright:string;fumsToken?:string;source?:string};
 if(Deno.env.get('NTLH_SOURCE')==='local'){
   if(Deno.env.get('NTLH_LOCAL_AUTHORIZED')!=='true')return out({error:'Uso compartilhado da NTLH local ainda não autorizado'},503);
   const {data:t,error:te}=await db.from('journey_local_texts').select('content,pdf_start,pdf_end').eq('api_id',c.api_id).single();
   if(te||!t?.content)return out({error:'Capítulo não importado'},503);
   reading={content:t.content,reference:c.api_id,copyright:'Nova Tradução na Linguagem de Hoje, © 2000 Sociedade Bíblica do Brasil. PDF digitalizado, páginas '+t.pdf_start+'–'+t.pdf_end+'.',source:'local'};
 }else{
   if(!api||!bible)return out({error:'NTLH ainda não licenciada/configurada'},503);
   const r=await fetch(`https://rest.api.bible/v1/bibles/${encodeURIComponent(bible)}/chapters/${encodeURIComponent(c.api_id)}?content-type=text&include-verse-numbers=true&include-titles=false`,{headers:{'api-key':api}});
   if(!r.ok)return out({error:'Não foi possível carregar a tradução licenciada'},502);
   const j=await r.json(); if(typeof j.data?.content!=='string'||!j.data.content.trim()||!j.meta?.fumsToken||!j.data?.copyright)return out({error:'Resposta incompleta do provedor'},502);
   reading={content:j.data.content,reference:j.data.reference,copyright:j.data.copyright,fumsToken:j.meta.fumsToken,source:'api'};
 }
 const {error:openError}=await db.rpc('journey_open',{p_user:user.id,p_day:day,p_ordinal:ordinal}); if(openError)return out({error:'Não foi possível iniciar capítulo'},409);
 const {data:notes}=await db.from('journey_notes').select('term,verse,original,transliteration,explanation,edition,source_url').eq('chapter_id',c.chapter_id).eq('approved',true);
 return out({...reading,notes:notes??[]});
 }catch{return out({error:'Falha ao consultar leitura'},500);}
});
