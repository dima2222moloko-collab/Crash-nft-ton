create table if not exists public.topup_requests (
  id uuid primary key default gen_random_uuid(),
  tg_id bigint not null,
  tg_name text,
  kind text not null default 'TON' check (kind in ('TON','Stars','Gift')),
  amount_ton numeric(18,3) not null check (amount_ton > 0),
  status text not null default 'pending' check (status in ('pending','credited','rejected')),
  created_at timestamptz not null default now(),
  credited_at timestamptz
);
create index if not exists topup_requests_pending_idx on public.topup_requests(status, created_at desc);

create table if not exists public.game_balances (
  tg_id bigint primary key,
  balance numeric(18,3) not null default 0 check (balance >= 0),
  updated_at timestamptz not null default now()
);

alter table public.topup_requests enable row level security;
alter table public.game_balances enable row level security;
-- No client policies: all access goes through the Edge Function using service role.
revoke all on public.topup_requests from anon, authenticated;
revoke all on public.game_balances from anon, authenticated;

create or replace function public.credit_topup(p_request_id uuid)
returns table (tg_id bigint, new_balance numeric)
language plpgsql security definer set search_path = public
as $$
declare r public.topup_requests%rowtype; b numeric(18,3);
begin
  select * into r from public.topup_requests where id=p_request_id for update;
  if not found then raise exception 'request_not_found'; end if;
  if r.status <> 'pending' then raise exception 'request_not_pending'; end if;
  insert into public.game_balances(tg_id,balance) values(r.tg_id,r.amount_ton)
    on conflict(tg_id) do update set balance=public.game_balances.balance+excluded.balance, updated_at=now()
    returning balance into b;
  update public.topup_requests set status='credited',credited_at=now() where id=p_request_id;
  return query select r.tg_id,b;
end $$;
revoke all on function public.credit_topup(uuid) from public, anon, authenticated;
grant execute on function public.credit_topup(uuid) to service_role;
