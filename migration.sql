-- Apply after the existing schemas in Supabase SQL Editor.
create table if not exists public.player_presence (
 tg_id bigint primary key, last_seen timestamptz not null default now()
);
create table if not exists public.crash_public_bets (
 tg_id bigint not null, round_id bigint not null, player_name text not null,
 amount numeric not null, cashout numeric not null default 0,
 primary key(tg_id,round_id)
);
create index if not exists crash_public_bets_round_idx on public.crash_public_bets(round_id);
create table if not exists public.gift_withdrawals (
 id uuid primary key default gen_random_uuid(), tg_id bigint not null, tg_name text,
 gift_key text not null, gift_name text not null, gift_value numeric not null,
 status text not null default 'pending' check(status in ('pending','sent','rejected')),
 created_at timestamptz not null default now(), completed_at timestamptz
);
create unique index if not exists gift_withdrawals_pending_unique on public.gift_withdrawals(tg_id,gift_key) where status='pending';
alter table public.player_presence enable row level security;
alter table public.crash_public_bets enable row level security;
alter table public.gift_withdrawals enable row level security;
revoke all on public.player_presence, public.crash_public_bets, public.gift_withdrawals from anon, authenticated;
