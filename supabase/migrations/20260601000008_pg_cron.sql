-- ============================================
-- MIGRATION 008: pg_cron Scheduled Jobs
-- ============================================

-- Enable pg_cron extension (may require Pro plan)
create extension if not exists pg_cron with schema extensions;

-- Daily payment reminder scan at 08:00 UTC
select cron.schedule(
  'payment-reminder-scan',
  '0 8 * * *',
  $$
    insert into public.notifications (recipient_id, type, title, body, related_id)
    select
      p.student_id,
      'payment_reminder'::public.notification_type,
      case
        when p.due_date < current_date then 'Payment Overdue'
        else 'Payment Due Soon'
      end,
      case
        when p.due_date < current_date then
          'Your payment of ' || p.amount || ' EGP is overdue since ' || to_char(p.due_date, 'Mon DD, YYYY') || '.'
        else
          'Your payment of ' || p.amount || ' EGP is due on ' || to_char(p.due_date, 'Mon DD, YYYY') || '.'
      end,
      p.id
    from public.payments p
    where p.status = 'pending'
      and p.due_date <= current_date + interval '2 days'
      and not exists (
        select 1 from public.notifications n
        where n.related_id = p.id
          and n.type = 'payment_reminder'
          and n.created_at > now() - interval '1 day'
      );
  $$
);
