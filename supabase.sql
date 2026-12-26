-- Solo para un proyecto Supabase nuevo y dedicado. Datos de demostración.
begin;
create extension if not exists vector with schema extensions;
set local search_path = public, extensions;
create table public.documents (
 id bigint generated always as identity primary key,
 content text not null,
 metadata jsonb not null default '{"source":"grupo_up_comercial_v1"}',
 embedding vector(1536)
);
alter table public.documents enable row level security;
revoke all on public.documents from public, anon, authenticated;
grant select, update(embedding) on public.documents to service_role;
insert into public.documents(content) values
('Cleaning Up ofrece limpieza institucional y final de obra. Consultar localidad, alcance o superficie y fecha.'),
('Market Up comercializa insumos de higiene y bobinas de papel. Solicitar producto, cantidad, presentación y localidad.'),
('Paint Up ofrece pintura. Solicitar tipo de trabajo, superficie, localidad y fecha.'),
('Safe Up ofrece seguridad privada. Consultar únicamente localidad, alcance general y fecha. No solicitar detalles sensibles.');
create function public.match_documents(query_embedding vector(1536),match_count int default 3,filter jsonb default '{}')
returns table(id bigint,content text,metadata jsonb,similarity double precision)
language sql stable security invoker set search_path=public,extensions as $$
 select d.id,d.content,d.metadata,1-(d.embedding <=> query_embedding)
 from public.documents d where d.embedding is not null and d.metadata @> filter
 order by d.embedding <=> query_embedding limit greatest(1,least(match_count,3))
$$;
revoke execute on function public.match_documents(vector,int,jsonb) from public,anon,authenticated;
grant execute on function public.match_documents(vector,int,jsonb) to service_role;
commit;
