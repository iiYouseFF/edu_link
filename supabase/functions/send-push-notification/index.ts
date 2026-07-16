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

    // Get the notification record that triggered this
    const payload = await req.json();
    const notificationId = payload.record?.id;

    if (!notificationId) {
      return new Response(JSON.stringify({ error: "No notification ID" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Fetch notification with recipient info
    const { data: notification, error: notifError } = await admin
      .from("notifications")
      .select("*, profiles!recipient_id(full_name)")
      .eq("id", notificationId)
      .single();

    if (notifError || !notification) {
      return new Response(JSON.stringify({ error: "Notification not found" }), {
        status: 404,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Fetch FCM tokens for the recipient
    const { data: tokens, error: tokenError } = await admin
      .from("push_tokens")
      .select("token, platform")
      .eq("user_id", notification.recipient_id);

    if (tokenError || !tokens || tokens.length === 0) {
      return new Response(
        JSON.stringify({ message: "No push tokens found" }),
        {
          status: 200,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    // Send push notification to each device
    const fcmServerKey = Deno.env.get("FCM_SERVER_KEY");
    const results = [];

    for (const pushToken of tokens) {
      try {
        const message = {
          to: pushToken.token,
          notification: {
            title: notification.title,
            body: notification.body,
          },
          data: {
            type: notification.type,
            related_id: notification.related_id || "",
            notification_id: notificationId,
          },
        };

        const response = await fetch(
          "https://fcm.googleapis.com/fcm/send",
          {
            method: "POST",
            headers: {
              "Content-Type": "application/json",
              Authorization: `key=${fcmServerKey}`,
            },
            body: JSON.stringify(message),
          }
        );

        const result = await response.json();
        results.push({ platform: pushToken.platform, result });
      } catch (err) {
        results.push({
          platform: pushToken.platform,
          error: err.message,
        });
      }
    }

    return new Response(JSON.stringify({ success: true, results }), {
      status: 200,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (error) {
    return new Response(JSON.stringify({ error: "INTERNAL_ERROR" }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
