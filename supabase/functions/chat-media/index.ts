import { createClient } from "npm:@supabase/supabase-js@2";
import { createRemoteJWKSet, jwtVerify } from "npm:jose@5";

const bucketName = "chat-media";
const maxFileSizeBytes = 3 * 1024 * 1024;
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const firebaseKeys = createRemoteJWKSet(
  new URL(
    "https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com",
  ),
);

function jsonResponse(status: number, body: Record<string, unknown>) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function objectPathParts(path: string) {
  const parts = path.split("/");
  if (
    parts.length !== 3 ||
    !/^[A-Za-z0-9_-]+$/.test(parts[0]) ||
    !/^[A-Za-z0-9_-]+$/.test(parts[1]) ||
    !/^[A-Za-z0-9-]+\.(jpg|m4a)$/.test(parts[2])
  ) {
    return null;
  }
  return parts;
}

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return jsonResponse(405, { error: "Only POST requests are supported." });
  }

  const projectId = Deno.env.get("FIREBASE_PROJECT_ID");
  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!projectId || !supabaseUrl || !serviceRoleKey) {
    return jsonResponse(500, { error: "Media service is not configured." });
  }

  const authorization = request.headers.get("Authorization") ?? "";
  const token = authorization.startsWith("Bearer ")
    ? authorization.slice("Bearer ".length)
    : "";
  if (!token) return jsonResponse(401, { error: "Sign in to use chat media." });

  let uid: string;
  try {
    const verified = await jwtVerify(token, firebaseKeys, {
      issuer: `https://securetoken.google.com/${projectId}`,
      audience: projectId,
    });
    uid = verified.payload.sub ?? "";
    if (!uid) throw new Error("Firebase token has no user ID.");
  } catch {
    return jsonResponse(401, { error: "Your session is invalid or expired." });
  }

  let body: Record<string, unknown>;
  try {
    const parsed: unknown = await request.json();
    if (typeof parsed !== "object" || parsed === null || Array.isArray(parsed)) {
      return jsonResponse(400, { error: "Invalid media request." });
    }
    body = parsed as Record<string, unknown>;
  } catch {
    return jsonResponse(400, { error: "Invalid media request." });
  }

  const action = body.action;
  const conversationId = body.conversationId;
  if (
    typeof conversationId !== "string" ||
    !/^[A-Za-z0-9_-]{1,128}$/.test(conversationId)
  ) {
    return jsonResponse(400, { error: "Invalid conversation ID." });
  }

  try {
    const conversationUrl =
      `https://firestore.googleapis.com/v1/projects/${projectId}` +
      `/databases/(default)/documents/conversations/${conversationId}`;
    const conversationResponse = await fetch(conversationUrl, {
      headers: { Authorization: `Bearer ${token}` },
    });
    if (conversationResponse.status === 403 || conversationResponse.status === 404) {
      return jsonResponse(403, { error: "You cannot access this conversation." });
    }
    if (!conversationResponse.ok) {
      return jsonResponse(502, { error: "Could not verify conversation access." });
    }
    const conversation = await conversationResponse.json();
    const participants: string[] =
      conversation.fields?.participantIds?.arrayValue?.values
        ?.map((value: { stringValue?: string }) => value.stringValue)
        .filter((value: unknown): value is string => typeof value === "string") ??
      [];
    if (!participants.includes(uid)) {
      return jsonResponse(403, { error: "You are not a member of this conversation." });
    }

    const storage = createClient(supabaseUrl, serviceRoleKey).storage.from(
      bucketName,
    );

    if (action === "upload") {
      const type = body.type;
      const data = body.data;
      if (
        (type !== "image" && type !== "audio") ||
        typeof data !== "string" ||
        data.length === 0 ||
        data.length > Math.ceil(maxFileSizeBytes * 4 / 3) + 4
      ) {
        return jsonResponse(400, { error: "Invalid media file." });
      }

      const contentType = type === "image" ? "image/jpeg" : "audio/mp4";
      const extension = type === "image" ? "jpg" : "m4a";
      let bytes: Uint8Array;
      try {
        const decoded = atob(data);
        bytes = Uint8Array.from(decoded, (character) => character.charCodeAt(0));
      } catch {
        return jsonResponse(400, { error: "Media data is not valid base64." });
      }
      if (bytes.length === 0 || bytes.length > maxFileSizeBytes) {
        return jsonResponse(413, { error: "Media exceeds the 3 MB limit." });
      }

      const path = `${conversationId}/${uid}/${crypto.randomUUID()}.${extension}`;
      const { error } = await storage.upload(path, new Blob([bytes], {
        type: contentType,
      }), {
        contentType,
        upsert: false,
      });
      if (error) throw error;
      return jsonResponse(200, { path });
    }

    if (action === "signedUrl" || action === "delete") {
      const path = body.path;
      if (typeof path !== "string") {
        return jsonResponse(400, { error: "Invalid media path." });
      }
      const parts = objectPathParts(path);
      if (!parts || parts[0] !== conversationId) {
        return jsonResponse(400, { error: "Invalid media path." });
      }
      if (action === "delete" && parts[1] !== uid) {
        return jsonResponse(403, { error: "You cannot delete this media." });
      }
      if (action === "delete") {
        const { error } = await storage.remove([path]);
        if (error) throw error;
        return jsonResponse(200, { deleted: true });
      }

      const { data, error } = await storage.createSignedUrl(path, 60 * 60);
      if (error) throw error;
      return jsonResponse(200, { signedUrl: data.signedUrl });
    }

    return jsonResponse(400, { error: "Unsupported media action." });
  } catch (error) {
    return jsonResponse(500, {
      error: error instanceof Error ? error.message : "Media request failed.",
    });
  }
});
