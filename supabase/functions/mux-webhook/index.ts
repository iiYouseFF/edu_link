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

    // Verify Mux webhook signature
    const muxSigningKey = Deno.env.get("MUX_SIGNING_KEY");
    const muxSecretKey = Deno.env.get("MUX_SECRET_KEY");

    const body = await req.text();
    const signature = req.headers.get("mux-signature") || "";

    // In production, verify HMAC signature here
    // For now, we trust the webhook

    const event = JSON.parse(body);
    const eventType = event.type;
    const asset = event.data?.asset;

    if (!asset) {
      return new Response(JSON.stringify({ error: "No asset data" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const assetId = asset.id;

    if (eventType === "video.asset.ready") {
      // Video transcoding complete
      const playbackUrl = asset.playback_ids?.[0]?.policy === "public"
        ? `https://stream.mux.com/${asset.playback_ids[0].id}.m3u8`
        : null;

      const { error } = await admin
        .from("videos")
        .update({
          status: "ready",
          video_url: playbackUrl,
        })
        .eq("mux_asset_id", assetId);

      if (error) throw error;

      return new Response(JSON.stringify({ success: true, status: "ready" }), {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    if (eventType === "video.asset.errored") {
      const { error } = await admin
        .from("videos")
        .update({ status: "failed" })
        .eq("mux_asset_id", assetId);

      if (error) throw error;

      return new Response(JSON.stringify({ success: true, status: "failed" }), {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    return new Response(JSON.stringify({ message: "Event type not handled" }), {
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
