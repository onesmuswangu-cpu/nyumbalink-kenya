create or replace function public.create_move_payout_on_completion()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.booking_status = 'completed'
     and old.booking_status is distinct from 'completed'
     and new.payment_status = 'paid'
     and new.payout_status = 'ready'
     and not exists (
       select 1
       from public.move_disputes d
       where d.booking_id = new.id
         and d.status in ('open','under_review','refund_required')
     ) then
    insert into public.move_payout_records (
      booking_id, provider_id, gross_amount, commission_rate,
      commission_amount, net_amount, payout_status
    )
    values (
      new.id, new.provider_id, new.total_price, 20.00,
      new.commission_amount, new.provider_amount, 'ready'
    )
    on conflict (booking_id) do nothing;
  end if;
  return new;
end;
$$;

revoke all on function public.create_move_payout_on_completion() from public, anon, authenticated;

drop trigger if exists create_move_payout_after_customer_confirmation on public.move_bookings;
create trigger create_move_payout_after_customer_confirmation
after update of booking_status on public.move_bookings
for each row
execute function public.create_move_payout_on_completion();
