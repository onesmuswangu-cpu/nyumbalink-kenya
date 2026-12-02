
drop index if exists public.move_payout_accounts_provider_id_idx;
create unique index if not exists move_payout_accounts_provider_method_key on public.move_payout_accounts(provider_id,payout_method);
