import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", {
      headers: {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Methods": "POST, OPTIONS",
        "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
      },
    });
  }

  try {
    const { to, subject, html, from, gmailUser, gmailPass } = await req.json();

    if (!to || !subject || !html) {
      return new Response(JSON.stringify({ error: "Missing required fields: to, subject, html" }), {
        status: 400,
        headers: { "Content-Type": "application/json", "Access-Control-Allow-Origin": "*" },
      });
    }

    if (!gmailUser || !gmailPass) {
      return new Response(JSON.stringify({ error: "Gmail credentials not configured" }), {
        status: 500,
        headers: { "Content-Type": "application/json", "Access-Control-Allow-Origin": "*" },
      });
    }

    const senderEmail = from || gmailUser;

    // Build raw MIME message
    const boundary = "----=_Part_" + Math.random().toString(36).substring(2);
    const rawMessage = [
      `From: FitnessCenter Reports <${senderEmail}>`,
      `To: ${to}`,
      `Subject: ${subject}`,
      `MIME-Version: 1.0`,
      `Content-Type: multipart/alternative; boundary="${boundary}"`,
      ``,
      `--${boundary}`,
      `Content-Type: text/html; charset=UTF-8`,
      `Content-Transfer-Encoding: 7bit`,
      ``,
      html,
      `--${boundary}--`,
    ].join("\r\n");

    // TLS connection to Gmail SMTP (port 465)
    const encoder = new TextEncoder();
    const decoder = new TextDecoder();
    const conn = await Deno.connectTls({ hostname: "smtp.gmail.com", port: 465 });

    const writer = conn.writable.getWriter();
    const reader = conn.readable.getReader();

    async function readResponse(): Promise<string> {
      const chunks: Uint8Array[] = [];
      try {
        while (true) {
          const { value, done } = await reader.read();
          if (done || !value) break;
          chunks.push(value);
          const text = decoder.decode(value);
          if (text.includes("\r\n")) break;
        }
      } catch (_) {}
      if (chunks.length === 0) return '';
      const combined = new Uint8Array(chunks.reduce((acc, c) => acc + c.length, 0));
      let offset = 0;
      for (const chunk of chunks) {
        combined.set(chunk, offset);
        offset += chunk.length;
      }
      return decoder.decode(combined);
    }

    async function sendCommand(cmd: string): Promise<string> {
      await writer.write(encoder.encode(cmd + "\r\n"));
      return await readResponse();
    }

    // SMTP handshake
    await readResponse(); // Server banner
    await sendCommand(`EHLO fitnesscenter.local`);
    await sendCommand(`AUTH LOGIN`);
    await sendCommand(btoa(gmailUser));
    await sendCommand(btoa(gmailPass));
    await sendCommand(`MAIL FROM:<${senderEmail}>`);
    await sendCommand(`RCPT TO:<${to}>`);
    await sendCommand(`DATA`);
    await sendCommand(rawMessage + "\r\n.");
    await sendCommand(`QUIT`);

    await writer.close();
    await reader.cancel();
    conn.close();

    return new Response(JSON.stringify({ success: true, id: `smtp-${Date.now()}` }), {
      status: 200,
      headers: { "Content-Type": "application/json", "Access-Control-Allow-Origin": "*" },
    });
  } catch (err) {
    return new Response(JSON.stringify({ error: String(err) }), {
      status: 500,
      headers: { "Content-Type": "application/json", "Access-Control-Allow-Origin": "*" },
    });
  }
});
