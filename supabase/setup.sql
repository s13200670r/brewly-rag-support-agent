-- Brewly support assistant: run this once in Supabase > SQL Editor.

-- 1) Vector store for the policy documents (RAG)
create extension if not exists vector;

create table if not exists documents (
  id bigserial primary key,
  content text,
  metadata jsonb,
  embedding vector(1536)   -- OpenAI text-embedding-3-small
);

create or replace function match_documents (
  query_embedding vector(1536),
  match_count int default null,
  filter jsonb default '{}'
) returns table (
  id bigint,
  content text,
  metadata jsonb,
  similarity float
)
language plpgsql
as $$
#variable_conflict use_column
begin
  return query
  select
    id,
    content,
    metadata,
    1 - (documents.embedding <=> query_embedding) as similarity
  from documents
  where metadata @> filter
  order by documents.embedding <=> query_embedding
  limit match_count;
end;
$$;

-- 2) Product catalog (structured data the agent looks up with a tool)
create table if not exists products (
  sku text primary key,
  name text not null,
  category text not null,
  price_eur numeric(8,2) not null,
  stock int not null,
  description text
);

insert into products (sku, name, category, price_eur, stock, description) values
  ('GR-PRO',   'Brewly Burr Grinder Pro',        'Electric grinder', 189.00, 14, '40 grind settings, flat steel burrs, good for espresso and filter'),
  ('GR-MINI',  'Brewly Hand Grinder Mini',       'Manual grinder',    49.00, 32, 'Ceramic burrs, 25 g capacity, ideal for pour-over and travel'),
  ('GR-HAND',  'Brewly Hand Grinder Steel',      'Manual grinder',    89.00,  0, 'Stainless steel conical burrs, 35 g capacity. Back in stock in January'),
  ('ES-HOME',  'Brewly Espresso Home',           'Espresso machine', 349.00,  6, '15 bar pump, steam wand, 1.5 L tank'),
  ('ES-DUAL',  'Brewly Espresso Dual Boiler',    'Espresso machine', 899.00,  2, 'Dual boiler, PID temperature control, pressure gauge'),
  ('KT-GOOSE', 'Brewly Gooseneck Kettle',        'Kettle',            69.00, 21, 'Electric, temperature control 40-100 C, 1 L'),
  ('SC-TIMER', 'Brewly Scale with Timer',        'Scale',             35.00, 40, '0.1 g precision, built-in timer, USB-C rechargeable'),
  ('PO-V60',   'Ceramic Pour-Over Dripper',      'Brewer',            24.00, 55, 'Size 02, white ceramic'),
  ('FP-800',   'French Press 800 ml',            'Brewer',            29.00, 18, 'Borosilicate glass, stainless steel frame'),
  ('FL-100',   'Paper Filters 02 (100 pcs)',     'Accessory',          6.50, 120, 'Unbleached paper filters for 02 drippers'),
  ('DS-250',   'Descaling Solution 250 ml',      'Accessory',          9.90, 75, 'Enough for 4 descaling cycles'),
  ('BN-ETH',   'Ethiopia Yirgacheffe Beans 250 g','Coffee beans',      14.50, 60, 'Light roast, notes of jasmine and lemon'),
  ('BN-COL',   'Colombia Huila Beans 250 g',     'Coffee beans',      12.90, 0,  'Medium roast, notes of caramel and red apple. Restock next week'),
  ('GC-50',    'Digital Gift Card 50 EUR',       'Gift card',         50.00, 999, 'Valid for 2 years')
on conflict (sku) do nothing;
