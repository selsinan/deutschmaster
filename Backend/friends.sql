begin;
grant delete on public.friends to authenticated;
drop policy if exists remove_friend on public.friends;
create policy remove_friend on public.friends for delete to authenticated
  using (auth.uid() in (sender, recipient));
commit;
