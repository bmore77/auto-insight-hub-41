import { createFileRoute, Outlet, redirect } from "@tanstack/react-router";
import { ShieldAlert } from "lucide-react";
import { supabase } from "@/integrations/supabase/client";
import { SignOutButton } from "@/components/SignOutButton";

export const Route = createFileRoute("/_authenticated")({
  ssr: false,
  beforeLoad: async () => {
    const { data, error } = await supabase.auth.getUser();
    if (error || !data.user) throw redirect({ to: "/auth" });
    // Display only: the database enforces team membership on every read and write.
    const { data: roles } = await supabase
      .from("user_roles")
      .select("role")
      .eq("user_id", data.user.id)
      .eq("role", "member");
    return { user: data.user, isMember: (roles?.length ?? 0) > 0 };
  },
  component: AuthenticatedLayout,
});

function AuthenticatedLayout() {
  const { isMember, user } = Route.useRouteContext();
  return (
    <>
      <SignOutButton />
      {isMember ? <Outlet /> : <AccessPending email={user.email ?? ""} />}
    </>
  );
}

function AccessPending({ email }: { email: string }) {
  return (
    <main className="flex min-h-screen items-center justify-center bg-background px-6">
      <div className="w-full max-w-md rounded-2xl border border-border bg-card p-8 text-center shadow-sm">
        <div className="mx-auto mb-5 flex h-11 w-11 items-center justify-center rounded-full bg-muted text-muted-foreground">
          <ShieldAlert className="h-5 w-5" />
        </div>
        <h1 className="font-display text-xl font-semibold text-foreground">
          This account does not have access
        </h1>
        <p className="mt-3 text-sm leading-relaxed text-muted-foreground">
          The dashboard is limited to AutoCanada team members. Sign in with your
          confirmed company email address, or ask the dashboard owner to add
          {email ? ` ${email}` : " your account"}.
        </p>
      </div>
    </main>
  );
}
