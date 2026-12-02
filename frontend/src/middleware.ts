import { defineMiddleware } from "astro:middleware";
import { env } from "cloudflare:workers";
import { createServerClient, parseCookieHeader } from "@supabase/ssr";
import type { Database } from "./lib/types";

export const onRequest = defineMiddleware(async (context, next) => {
  const supabaseUrl =
    env.PUBLIC_SUPABASE_URL || import.meta.env.PUBLIC_SUPABASE_URL;
  const supabaseAnonKey =
    env.PUBLIC_SUPABASE_ANON_KEY || import.meta.env.PUBLIC_SUPABASE_ANON_KEY;

  if (!supabaseUrl || !supabaseAnonKey) {
    return new Response(
      "Missing Supabase environment variables in Worker settings",
      { status: 500 },
    );
  }

  const supabase = createServerClient<Database>(supabaseUrl, supabaseAnonKey, {
    cookies: {
      getAll() {
        return parseCookieHeader(context.request.headers.get("Cookie") ?? "");
      },
      setAll(cookiesToSet) {
        cookiesToSet.forEach(({ name, value, options }) => {
          context.cookies.set(name, value, options);
        });
      },
    },
  });

  context.locals.supabase = supabase;

  const {
    data: { session },
  } = await supabase.auth.getSession();
  context.locals.session = session;
  context.locals.user = session?.user ?? null;
  context.locals.accessToken = session?.access_token ?? null;

  if (context.url.pathname.startsWith("/dashboard") && !session) {
    return context.redirect("/login");
  }

  return next();
});
