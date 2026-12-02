<!-- LOVABLE:BEGIN -->
> [!IMPORTANT]
> This project is connected to [Lovable](https://lovable.dev). Avoid rewriting
> published git history — force pushing, or rebasing/amending/squashing commits
> that are already pushed — as it rewrites history on Lovable's side and the
> user will likely lose their project history.
>
> Commits you push to the connected branch sync back to Lovable and show up in
> the editor, so keep the branch in a working state.
<!-- LOVABLE:END -->

## Access control

- Dashboard tables and the screenshot bucket are gated by `public.has_role(auth.uid(), 'member')`, never by "any signed-in user" — sign-up is open, so authentication alone is not authorization.
- Roles live only in `public.user_roles`; membership is granted by the `grant_team_membership` trigger on confirmed company emails. Client-side `isMember` checks are display-only.
- Paid server functions (screenshot parsing) must call the member check before doing work.
