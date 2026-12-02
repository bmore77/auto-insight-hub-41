import { createServerFn } from "@tanstack/react-start";
import { z } from "zod";

import { requireSupabaseAuth } from "@/integrations/supabase/auth-middleware";
import { runScreenshotParse } from "./screenshot-parse.server";
import type { ParseResult } from "./screenshot-parse.types";

export type { ParsedRow, ParsedTable, ParseResult } from "./screenshot-parse.types";

/** Cap payload size so a single request cannot push huge images at the AI gateway. */
const MAX_IMAGE_CHARS = 12_000_000; // ~9MB decoded

const imageSchema = z
  .string()
  .min(20)
  .max(MAX_IMAGE_CHARS)
  .refine((value) => value.startsWith("data:image/"), {
    message: "Only image data URLs are accepted",
  });

const Input = z.object({
  /** Data URLs (data:image/png;base64,...) — one per screenshot. */
  images: z.array(imageSchema).min(1).max(6),
});

const SingleInput = z.object({ image: imageSchema });

type AuthContext = {
  supabase: {
    rpc: (
      fn: "has_role",
      args: { _user_id: string; _role: "member" },
    ) => PromiseLike<{ data: boolean | null; error: unknown }>;
  };
  userId: string;
};

/** The screenshot reader costs money per call, so it is limited to team members. */
async function assertTeamMember(context: AuthContext) {
  const { data, error } = await context.supabase.rpc("has_role", {
    _user_id: context.userId,
    _role: "member",
  });
  if (error || data !== true) throw new Error("Forbidden: team members only");
}

/** Parse a set of screenshots that belong to the same report. Requires a signed-in team member. */
export const parseScreenshots = createServerFn({ method: "POST" })
  .middleware([requireSupabaseAuth])
  .inputValidator((input: unknown) => Input.parse(input))
  .handler(async ({ data, context }): Promise<ParseResult> => {
    await assertTeamMember(context);
    return runScreenshotParse(data.images);
  });

/** Parse one screenshot on its own — used by the bulk import queue. Requires a signed-in team member. */
export const parseScreenshot = createServerFn({ method: "POST" })
  .middleware([requireSupabaseAuth])
  .inputValidator((input: unknown) => SingleInput.parse(input))
  .handler(async ({ data, context }): Promise<ParseResult> => {
    await assertTeamMember(context);
    return runScreenshotParse([data.image]);
  });
