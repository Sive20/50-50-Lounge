# 50/50 Lifestyle Lounge website
Static site, no build step. Preview: `python3 -m http.server`, open http://localhost:8000.

## Connect bookings
1. Create a Supabase project and run `supabase/setup.sql` in the SQL Editor.
2. Put the Project URL and anon key in `config.js` (never the service_role key).
3. Authentication: turn off public sign-ups, add each staff user, then run
   `insert into staff select id from auth.users where email='STAFF_EMAIL';`
4. Staff page: `/admin.html`.

## Email (business and customer)
Needs a Resend account with a verified domain.
`supabase secrets set RESEND_API_KEY=... HOOK_SECRET=long-random-text MAIL_FROM="50/50 <bookings@yourdomain>"`
`supabase functions deploy notify --no-verify-jwt`
Then add a Database Webhook: reservations, INSERT, POST to the function URL, header `x-secret`.
Confirm/Cancel does not email the customer; use the WhatsApp link on the staff page.

## Deploy
Upload this folder to Netlify, Vercel or cPanel hosting. Then set `og:image` in index.html to the full https URL.

## Edit
Menu and social links: `config.js`. Photos: `img/`.

## Test before launch
Make a booking, see it in admin.html, confirm it, check both emails, and check that a signed-out visitor cannot read reservations.

## Adding photos (no coding skills needed)
1. Copy the picture into the `img` folder (JPG, ideally under 400 KB, e.g. `party.jpg`).
2. Open `index.html`, find `<div class="gal" id="gal">`, copy one `<button>...</button>` block, paste it at the end, and change `img/steak.jpg` and the description to your new file.
3. To swap a photo elsewhere, change the `src="img/....jpg"` in that section. Each section has a comment above it saying what it does.
