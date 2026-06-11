// Resend Email Edge Function - v2
// Uses Resend HTTPS API (api.resend.com) - NOT SMTP
// Resolves all previous SMTP authentication failures

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

const RESEND_API_URL = "https://api.resend.com/emails";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Content-Type": "application/json",
};

function jsonResponse(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: corsHeaders,
  });
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  try {
    const payload = await req.json();
    const {
      to,
      subject,
      html,
      text,
      from,
      fromName,
      apiKey,
      replyTo,
      tags,
    } = payload || {};

    if (!to || !subject || (!html && !text)) {
      return jsonResponse(
        {
          error:
            "Missing required fields: to, subject, and html or text are required",
        },
        400,
      );
    }

    // 1) Resolve API key: payload > env > DB
    let resolvedApiKey = apiKey || Deno.env.get("RESEND_API_KEY") || "";

    if (!resolvedApiKey) {
      // Fetch from app_config table
      const supabaseUrl = Deno.env.get("SUPABASE_URL");
      const supabaseKey =
        Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ||
        Deno.env.get("SUPABASE_ANON_KEY");
      if (supabaseUrl && supabaseKey) {
        try {
          const cfgRes = await fetch(
            `${supabaseUrl}/rest/v1/app_config?key=eq.resend_api_key&select=value`,
            {
              headers: {
                apikey: supabaseKey,
                Authorization: `Bearer ${supabaseKey}`,
              },
            },
          );
          if (cfgRes.ok) {
            const rows = await cfgRes.json();
            if (Array.isArray(rows) && rows[0]?.value) {
              resolvedApiKey = rows[0].value;
            }
          }
        } catch (_) {}
      }
    }

    if (!resolvedApiKey) {
      return jsonResponse(
        {
          error:
            "Resend API key not configured. Set it in app_config (resend_api_key) or pass apiKey in request body.",
        },
        500,
      );
    }

    // 2) Resolve "from" address: payload > env > DB > default
    let resolvedFrom = from || Deno.env.get("RESEND_FROM") || "";
    let resolvedFromName = fromName ||
      Deno.env.get("RESEND_FROM_NAME") ||
      "FitnessCenter Reports";

    if (!resolvedFrom) {
      const supabaseUrl = Deno.env.get("SUPABASE_URL");
      const supabaseKey =
        Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ||
        Deno.env.get("SUPABASE_ANON_KEY");
      if (supabaseUrl && supabaseKey) {
        try {
          const [emailRes, nameRes] = await Promise.all([
            fetch(
              `${supabaseUrl}/rest/v1/app_config?key=eq.resend_sender_email&select=value`,
              {
                headers: {
                  apikey: supabaseKey,
                  Authorization: `Bearer ${supabaseKey}`,
                },
              },
            ),
            fetch(
              `${supabaseUrl}/rest/v1/app_config?key=eq.resend_sender_name&select=value`,
              {
                headers: {
                  apikey: supabaseKey,
                  Authorization: `Bearer ${supabaseKey}`,
                },
              },
            ),
          ]);
          if (emailRes.ok) {
            const rows = await emailRes.json();
            if (Array.isArray(rows) && rows[0]?.value) {
              resolvedFrom = rows[0].value;
            }
          }
          if (nameRes.ok) {
            const rows = await nameRes.json();
            if (Array.isArray(rows) && rows[0]?.value) {
              resolvedFromName = rows[0].value;
            }
          }
        } catch (_) {}
      }
    }

    if (!resolvedFrom) {
      // Last-resort default: Resend's testing domain
      resolvedFrom = "onboarding@resend.dev";
    }

    // 3) Normalize recipients (to can be string or array)
    const toList = Array.isArray(to)
      ? to
      : String(to)
          .split(",")
          .map((s) => s.trim())
          .filter(Boolean);

    if (toList.length === 0) {
      return jsonResponse({ error: "No valid recipients" }, 400);
    }

    // 4) Build Resend API payload
    const resendPayload = {
      from: `${resolvedFromName} <${resolvedFrom}>`,
      to: toList,
      subject: String(subject),
    };
    if (html) resendPayload.html = String(html);
    if (text) resendPayload.text = String(text);
    if (replyTo) resendPayload.reply_to = String(replyTo);
    if (Array.isArray(tags) && tags.length > 0) resendPayload.tags = tags;

    // 5) Call Resend API
    const resendRes = await fetch(RESEND_API_URL, {
      method: "POST",
      headers: {
        Authorization: `Bearer ${resolvedApiKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify(resendPayload),
    });

    const resendText = await resendRes.text();
    let resendData;
    try {
      resendData = JSON.parse(resendText);
    } catch (_) {
      resendData = { raw: resendText };
    }

    if (!resendRes.ok) {
      return jsonResponse(
        {
          success: false,
          error: resendData?.message ||
            resendData?.error ||
            `Resend API error (${resendRes.status})`,
          status: resendRes.status,
          details: resendData,
        },
        502,
      );
    }

    return jsonResponse({
      success: true,
      id: resendData?.id || null,
      to: toList,
      from: `${resolvedFromName} <${resolvedFrom}>`,
      subject,
    });
  } catch (err) {
    return jsonResponse(
      { success: false, error: String(err?.message || err) },
      500,
    );
  }
});
