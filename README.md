# OM ENTERPRISES Website

Premium responsive website for OM ENTERPRISES, Mumbai, Maharashtra.

## Current modules
- `index.html` — responsive company homepage and services overview.
- `catalogue.html` — searchable product catalogue, category filters, local enquiry cart and WhatsApp enquiry handoff.
- `products.json` — starter catalogue data (12 sample entries; verify/replace with actual inventory and specifications).

## Run locally
Open `index.html` in a browser. The catalogue page loads `products.json` using fetch, so run the repository through a local static web server or GitHub Pages rather than opening catalogue.html as a file URL.

## Business contact shown on site
- Phone: +91 90827 07383
- Email: om_enterprise@yahoo.com
- Location: Mumbai, Maharashtra, India

## Important implementation status
The current catalogue is a frontend enquiry prototype. It does not take payments, confirm orders, store customer enquiries centrally, or provide authenticated customer/admin accounts. The browser cart uses local storage on the customer's device.

A production admin dashboard and customer accounts require a backend with authentication, database, storage, server-side authorization and deployment configuration. Never put service-role keys or private credentials in browser JavaScript. Configure the first admin through a secure server-side process; public users must not be able to create admin accounts or edit catalogue records.

## Recommended production backend
Use Supabase (Auth, Postgres and Storage) with Row Level Security:
- Public visitors: read published catalogue entries only.
- Authenticated customers: create and read only their own enquiries/orders.
- Admin: manage catalogue, categories, images and incoming enquiries.
- Admin privileges: assigned server-side to a verified account; never based on a client-supplied role field.

Before launch, confirm the actual product list, makes/models, specifications, pricing policy, delivery details, GST/business registration display preferences and privacy/terms content.
