create or replace function public.admin_credit_balance(p_tg_id bigint,p_amount numeric) returns numeric language plpgsql security definer set search_path=public as $$ declare b numeric(18,3); begin if p_tg_id<=0 or p_amount<=0 or p_amount>1000000 then raise exception 'bad_admin_credit'; end if; insert into public.game_balances(tg_id,balance) values(p_tg_id,p_amount) on conflict(tg_id) do update set balance=public.game_balances.balance+excluded.balance,updated_at=now() returning balance into b; return b; end $$;
revoke all on function public.admin_credit_balance(bigint,numeric) from public,anon,authenticated;
grant execute on function public.admin_credit_balance(bigint,numeric) to service_role;
create table if not exists public.nft_issue_requests(id uuid primary key default gen_random_uuid(),target_tg_id bigint not null,collection_slug text not null,collection_name text not null,status text not null default 'pending' check(status in ('pending','sent','failed')),created_by bigint not null,created_at timestamptz not null default now(),completed_at timestamptz);
create index if not exists nft_issue_requests_created_idx on public.nft_issue_requests(created_at desc);
alter table public.nft_issue_requests enable row level security;
revoke all on public.nft_issue_requests from anon,authenticated;
