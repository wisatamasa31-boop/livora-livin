# LIVORA Furniture Supply
Responsive English website and Supabase CMS/admin panel.

## Setup
1. Create a Supabase project (Singapore region recommended).
2. Run all SQL in supabase/schema.sql in Supabase SQL Editor.
3. Copy Project URL and publishable/anon key into config.js. These are public client values; NEVER use service_role/secret keys in browser code.
4. In Supabase Auth, create/invite the owner user, copy its UUID and run:
   insert into public.admin_profiles(user_id,role,active) values('YOUR_AUTH_USER_UUID','owner',true);
5. Disable public signups. Add your deployed Vercel URL and /admin.html to Supabase Auth redirect URLs.
6. Sign in at /admin.html.

## Vercel
Import this repository into Vercel, select the repository root, use no build command (static HTML), and deploy. Connect the GitHub main branch for automatic deployments.

## Gmail
The contact form stores messages in Supabase. To send notifications to Gmail, configure Supabase Auth SMTP for password recovery and an Edge Function/email provider (e.g. Resend) for new inquiries. Store credentials as Supabase secrets only; never in config.js. Gmail is the receiving inbox.

## Current setup status
The repository contains a front-end and SQL starter. A live Supabase project and Vercel deployment still need to be created and connected. The admin UI is a starter CMS for branding/content, products and inquiries; project/distribution editing and Gmail notification delivery are follow-on items.