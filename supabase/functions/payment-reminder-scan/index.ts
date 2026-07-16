import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const admin = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    // Scan for overdue or soon-due payments and insert notification rows
    const { data: overduePayments, error: scanError } = await admin
      .from("payments")
      .select("id, student_id, amount, due_date, status")
      .eq("status", "pending")
      .lte("due_date", new Date(Date.now() + 2 * 24 * 60 * 60 * 1000)
        .toISOString()
        .split("T")[0]);

    if (scanError) throw scanError;

    if (!overduePayments || overduePayments.length === 0) {
      return new Response(
        JSON.stringify({ message: "No pending payments to remind" }),
        {
          status: 200,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    let notificationsCreated = 0;

    for (const payment of overduePayments) {
      // Check if we already sent a reminder in the last 24 hours
      const { data: existing } = await admin
        .from("notifications")
        .select("id")
        .eq("related_id", payment.id)
        .eq("type", "payment_reminder")
        .gt("created_at", new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString())
        .limit(1);

      if (existing && existing.length > 0) continue;

      const isOverdue = new Date(payment.due_date) < new Date();
      const title = isOverdue ? "Payment Overdue" : "Payment Due Soon";
      const body = isOverdue
        ? `Your payment of ${payment.amount} EGP is overdue since ${new Date(payment.due_date).toLocaleDateString()}.`
        : `Your payment of ${payment.amount} EGP is due on ${new Date(payment.due_date).toLocaleDateString()}.`;

      const { error: insertError } = await admin
        .from("notifications")
        .insert({
          recipient_id: payment.student_id,
          type: "payment_reminder",
          title,
          body,
          related_id: payment.id,
        });

      if (!insertError) notificationsCreated++;
    }

    return new Response(
      JSON.stringify({
        success: true,
        paymentsScanned: overduePayments.length,
        notificationsCreated,
      }),
      {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  } catch (error) {
    return new Response(JSON.stringify({ error: "INTERNAL_ERROR" }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
