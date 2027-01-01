# OM ENTERPRISES Website

Premium responsive corporate ecommerce and enquiry experience for OM ENTERPRISES, Mumbai, Maharashtra.

## Current homepage build
- `index.html` — premium futuristic homepage with responsive navigation, company profile, service lines, institutional procurement section and contact details.
- `assets/css/site.css` — shared luxury navy / champagne-gold visual system, metallic-inspired borders, micro-grid and noise textures, glass surfaces, responsive layouts and reduced-motion support.
- `js/home.js` — product search, category filters, sorting, 3D pointer tilt, enquiry drawer, local enquiry selection and WhatsApp handoff.
- `products.json` — illustrative starter catalogue. Items are demo entries and do not represent confirmed stock, pricing or availability.
- `catalogue.html` — searchable catalogue that loads published products from Supabase when configured, falls back to clearly illustrative starter entries, and submits signed-in customer enquiry lists to the database.
- `account-login.html`, `account.html` — existing customer account interface.
- `admin-login.html` — owner sign-in with Supabase email/password and authenticator-app MFA (six-digit TOTP).
- `admin.html` — secure administrator console for product CRUD, category management, product image uploads and enquiry status updates. Access requires the server-assigned Supabase `app_metadata.role=admin` and MFA assurance level `aal2`.
- `supabase/storage.sql` — creates the public product-image bucket and restricts image uploads, updates and deletes to authenticated admins.
- `supabase/schema.sql` — database schema and row-level security setup.

## Run locally
Serve the repository root using a local static web server, then open `index.html`. Do not open pages directly as file URLs because the catalogue data is loaded with `fetch()`.

## Business information displayed
- OM ENTERPRISES
- Mumbai, Maharashtra, India
- Phone / WhatsApp: +91 90827 07383
- Email: om_enterprise@yahoo.com
- Additional contact / payment contact: +91 81692 80318

## Important functionality and launch status
The homepage enquiry list is a browser-side selection tool saved in local storage. It hands the selected products to WhatsApp; it is not an order placement, payment, stock reservation or payment confirmation system.

The sample catalogue is clearly marked as demo content. Replace it with the actual catalogue and verify all product specifications, images, prices and availability before publishing.

The customer and administrator pages require a configured Supabase project. Add the Supabase project URL and public anon key to `js/config.js`. Never place a service-role key or private credential in browser code. Assign the first administrator securely through Supabase app metadata / a trusted server-side process; customer signup must never grant administrator permissions. Open `admin-login.html` to sign in. The first authorised admin sign-in guides the owner through authenticator-app MFA enrolment; later sign-ins require the current six-digit code. Use a unique, strong password for the owner account, keep it private, and store recovery information securely. Never share the authenticator setup secret or verification codes. The service-role key must never be placed in browser code.

## Production checklist
1. Configure Supabase Auth, database and Storage.
2. Apply and verify `supabase/schema.sql` and `supabase/storage.sql`; test all row-level security and Storage policies.
3. Create/assign the trusted administrator account through Supabase Auth and server-controlled `app_metadata.role=admin`; configure Auth MFA/TOTP, enrol the owner through `admin-login.html`, and test customer/admin access separation.
4. Apply `supabase/customer-enquiry-rpc.sql` (also included in the main schema) to enable transactional, authenticated customer enquiry submissions. The customer catalogue enquiry list is saved to `customer_enquiries` and `enquiry_items`; WhatsApp remains a separate manual handoff.
5. Admin can review enquiries and update order fulfilment/tracking/invoice references. Customer dashboards show their own profile, enquiries, requested items and order updates. Order creation/payment processing is not enabled until a trusted order-creation workflow and payment gateway are configured.
5. Configure Storage policies using `supabase/storage.sql`, then upload the actual product catalogue through the admin console.
6. Configure a legitimate payment gateway only if online payments are required. Until then, no payment confirmation should be displayed.
7. Add verified business policies, delivery terms, GST details and privacy information.
8. Test mobile layouts, forms, access controls and deployment URLs before public launch.

## Deployment
The repository is prepared for static hosting such as GitHub Pages or another static host. A configured Supabase project is still required for real authentication and database-backed features. GitHub Pages alone does not provide a secure backend.
