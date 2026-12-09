import { createClerkClient, verifyToken } from "npm:@clerk/backend@1";
import { createClient } from "npm:@supabase/supabase-js@2";

// Deletes the caller's Clerk account and their backup row.
// The caller is identified by their Clerk session token, checked here.
const clerkSecretKey = Deno.env.get("CLERK_SECRET_KEY")!;
const clerk = createClerkClient({ secretKey: clerkSecretKey });
const admin = createClient(
  Deno.env.get("SUPABASE_URL")!,
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
);

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const token = (req.headers.get("Authorization") ?? "").replace(
    /^Bearer\s+/i,
    "",
  );
  if (!token) return json({ error: "not_logged_in" }, 401);

  let userId: string;
  try {
    userId = (await verifyToken(token, { secretKey: clerkSecretKey })).sub;
  } catch (_) {
    return json({ error: "invalid_token" }, 401);
  }

  try {
    await clerk.users.deleteUser(userId);
  } catch (error) {
    // Already deleted (e.g. a second try): carry on with the backup.
    if ((error as { status?: number }).status !== 404) {
      console.error("Clerk delete failed", error);
      return json({ error: "account_not_deleted" }, 500);
    }
  }

  const { error } = await admin.from("backups").delete().eq("user_id", userId);
  if (error) {
    console.error("Backup delete failed", error);
    return json({ error: "backup_not_deleted" }, 500);
  }
  return json({ ok: true });
});
