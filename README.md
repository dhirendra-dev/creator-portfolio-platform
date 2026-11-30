# Creator Studio — creator portfolio + admin backend

A customizable personal website for a creator who already has an Instagram presence and wants an independent home on the web.

## Features
- Responsive public creator portfolio, about and contact sections
- Editable profile, bio, location, accent, cover image and social links
- Portfolio entries with image, category, description, link and publish/draft state
- Supabase email/password authentication
- Owner dashboard for profile and portfolio management
- Supabase Row Level Security policies and admin allow-list

## Run locally
Requires Node.js 18+.
```bash
npm install
cp .env.example .env
npm run dev
```
Add your Supabase Project URL and anon/public key to `.env` (Project Settings → API).

## Backend setup
1. Create a Supabase project.
2. Run all of `supabase/schema.sql` in Supabase SQL Editor.
3. Enable Email authentication in Authentication → Providers.
4. Add local and deployed URLs in Authentication → URL Configuration.
5. Use **Create account** on the website with the owner's email.
6. Verify the email if confirmation is enabled.
7. Run this SQL with the exact owner email:
```sql
insert into public.site_admins (user_id, email)
select id, email from auth.users where email = 'owner@example.com'
on conflict (user_id) do nothing;
```
8. Sign in again. Only users in `site_admins` can manage the site.

**Security:** Never put the Supabase service-role key in frontend code or any VITE_ variable. Only the anon/public key belongs in the browser. Row Level Security is the access-control boundary.

## Customize
Use Dashboard → Profile to update public content. Use Dashboard → Portfolio to add, edit, publish, unpublish and delete entries. Image fields accept public image URLs. For production uploads, create a Supabase Storage bucket and restrict writes to the owner.

## Deploy
Import this repository into Vercel or Netlify. Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` as environment variables, deploy, then add the deployed domain to Supabase Auth redirect URLs.

## Instagram
This starter links to the creator's Instagram profile. It does not scrape Instagram or import private content. Automatic content import requires official Meta APIs, account eligibility, permissions and app configuration. Never share Instagram passwords with third parties.

## Production checklist
- Replace demo profile content and images
- Configure custom SMTP for reliable authentication emails
- Add privacy policy/terms if collecting visitor information
- Validate image uploads and set storage limits
- Back up the database regularly
