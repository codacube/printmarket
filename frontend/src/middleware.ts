import { defineMiddleware } from "astro:middleware";
import type { User } from "@supabase/supabase-js";
import { createSupabaseServerClient } from "./lib/supabase";

export const onRequest = defineMiddleware(async (context, next) => {
  const supabase = createSupabaseServerClient(context.request, context.cookies);
  const {
    data: { session },
  } = await supabase.auth.getSession();

  let user: User | null = null;
  if (session) {
    const { data, error } = await supabase.auth.getUser();
    if (error) throw error;
    user = data.user;
  }

  context.locals.user = user;
  context.locals.accessToken = user
    ? (await supabase.auth.getSession()).data.session?.access_token ?? null
    : null;

  if (
    !user &&
    (context.url.pathname === "/dashboard" ||
      context.url.pathname.startsWith("/dashboard/"))
  ) {
    return context.redirect("/login");
  }

  return next();
});
