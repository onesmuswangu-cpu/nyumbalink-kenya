CREATE OR REPLACE FUNCTION public.guard_move_payout_record_update()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path TO ''
AS $function$
BEGIN
  IF NOT coalesce(public.is_admin(), false) THEN
    RAISE EXCEPTION 'Only KAA NAMI administrators can update payout records';
  END IF;

  IF NEW.booking_id IS DISTINCT FROM OLD.booking_id
     OR NEW.provider_id IS DISTINCT FROM OLD.provider_id
     OR NEW.gross_amount IS DISTINCT FROM OLD.gross_amount
     OR NEW.commission_rate IS DISTINCT FROM OLD.commission_rate
     OR NEW.commission_amount IS DISTINCT FROM OLD.commission_amount
     OR NEW.net_amount IS DISTINCT FROM OLD.net_amount THEN
    RAISE EXCEPTION 'Payout identity and financial amounts are immutable';
  END IF;

  IF NEW.payout_status = 'paid' AND OLD.payout_status IS DISTINCT FROM 'paid' THEN
    IF NEW.payout_method NOT IN ('mpesa','bank_transfer')
       OR char_length(pg_catalog.btrim(coalesce(NEW.payout_reference,''))) < 5
       OR NEW.paid_at IS NULL THEN
      RAISE EXCEPTION 'A valid payout method, transfer reference and paid timestamp are required';
    END IF;
  END IF;
  RETURN NEW;
END;
$function$;

DROP TRIGGER IF EXISTS guard_move_payout_record_update ON public.move_payout_records;
CREATE TRIGGER guard_move_payout_record_update
BEFORE UPDATE ON public.move_payout_records
FOR EACH ROW EXECUTE FUNCTION public.guard_move_payout_record_update();

CREATE OR REPLACE FUNCTION public.sync_move_booking_payout_status()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO ''
AS $function$
BEGIN
  IF NEW.payout_status = 'paid' AND OLD.payout_status IS DISTINCT FROM 'paid' THEN
    IF auth.uid() IS NULL OR NOT coalesce(public.is_admin(), false) THEN
      RAISE EXCEPTION 'Administrator verification is required to record a provider payout';
    END IF;
    UPDATE public.move_bookings
       SET payout_status = 'paid', updated_at = pg_catalog.now()
     WHERE id = NEW.booking_id
       AND booking_status = 'completed'
       AND payment_status = 'paid'
       AND payout_status IN ('ready','processing');
    IF NOT FOUND THEN
      RAISE EXCEPTION 'Only completed, paid and eligible bookings can be marked paid out';
    END IF;
  END IF;
  RETURN NEW;
END;
$function$;

DROP TRIGGER IF EXISTS sync_move_booking_payout_status ON public.move_payout_records;
CREATE TRIGGER sync_move_booking_payout_status
AFTER UPDATE OF payout_status ON public.move_payout_records
FOR EACH ROW EXECUTE FUNCTION public.sync_move_booking_payout_status();