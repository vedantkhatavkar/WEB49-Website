# Web49

A futuristic, account-gated one-time website builder with 12 designs, English, Hindi and Marathi, additional pages, hosted HTML, ZIP downloads and a manually reconciled UPI checkout.

## Easiest Windows startup (Web49 v2.3)

Extract the entire ZIP, then double-click `START WEB49.cmd`. Approve optional Node.js and Python installations if needed, and enter the Brevo SMTP login and new SMTP key privately when requested. The PowerShell launcher creates its own Python environment, tests encrypted SMTP authentication without sending a message, builds the site, and opens the local browser on port 4173. Your sender is preconfigured as websitesss49@gmail.com; verify that sender in Brevo. Keep IP protection enabled: if SMTP is blocked, authorize your trusted outbound IP in Brevo Settings > Security > Authorized IPs and retry. Only test a newly generated key if a prior key was shared. If you change credentials, use `CHANGE EMAIL SETUP.cmd`.

The credentials and separate application keys are saved using Windows DPAPI (current user/machine), outside this project, and are not placed in GitHub. Account and order records are stored in the user's private local application data folder; use `OPEN DATA FOLDER.cmd` after stopping the server. This is a local test launch, not public hosting. Register a test account to confirm real inbox delivery. Keep the terminal open during use. The starter uses the bundled copy of the blank Excel workbook and refuses to overwrite known older local data; manual migration is required if there are existing accounts to carry over.

## Run the standalone project

Use Node.js 22 or 24 and Python 3 with openpyxl. The app has no npm dependencies. Install the Python runtime dependency and run these commands from the project root.

```sh
python3 -m pip install -r requirements.txt
npm test
npm run dev
```

Open http://localhost:4173 on the same computer. Development data is in .dev-data. Registration and reset require a real configured SMTP service (see below). Without it the UI reports that email delivery is unavailable. Automated account tests use a private in-memory test mailer and temporary workbook; no fake OTP mechanism exists in the live app. To test the owner queue, set ADMIN_KEY to a random secret before running the dev command. Without it the development server uses a random key that is never printed. Do not expose the development server publicly. The supplied payment image and link point to a real account even in development. Use the automated tests to simulate approval without transferring funds.

## Deploy independently

Use one Node server with a persistent disk or build the Dockerfile and attach a persistent volume at /data. This is a server application. A static host alone cannot process orders.

1. Set PUBLIC_ORIGIN to the exact public HTTPS origin without a path, for example `https://www.web49.com` only after you control that hostname.
2. Set ADMIN_KEY and a separate AUTH_SECRET in the host’s private environment settings. Generate two independent high-entropy random values, each at least 32 characters. Keep them out of the repository and keep AUTH_SECRET stable across restarts.
3. Set DATA_DIR to a writable persistent directory outside the public application files. Configure SMTP and optionally ACCOUNTS_XLSX as described below. The default is data on Node and /data in Docker. Set PORT if required. Keep this deployment to one instance.
4. For Node run `npm run build` and then `npm start`. For Docker use the included Dockerfile and expose port 8080. Use a managed HTTPS endpoint or reverse proxy, allow uploads up to 24 MiB, set request and storage limits and protect the admin endpoint from repeated login attempts.
5. Add your registered domain in the host's domain settings. Copy its specific DNS verification values and www target into your DNS provider. Enable HTTPS. Redirect the bare domain to www if desired. Verify the domain, review flow, draft navigation, owner login and account details before taking orders.
6. Back up DATA_DIR privately. It contains customer uploads, sites, orders and transaction references. Define a retention period, remove abandoned drafts periodically and monitor storage. Data from another installation does not transfer with the source code.

## Account access and the Excel workbook

- The home page is public. Let's get started opens account registration. A new customer must enter an email address, a password of at least 12 characters and its confirmation. A six-digit email OTP must be verified before the account is activated and a session is issued.
- Registered customers must sign in with their email and correct password. Forgot password sends an email code to an eligible registered address. A successful reset or sign-out invalidates prior sessions. OTPs expire in ten minutes, have five attempts, and are rate limited. Login attempts are rate limited. Session cookies are HTTP-only, SameSite and secure when running on HTTPS in production.
- Account records are stored in **one** private Excel workbook, by default `DATA_DIR/WEB49 USERS.xlsx`. The exact blank workbook supplied by the owner is bundled as `seed/WEB49 USERS.xlsx`. On first startup Web49 copies it to the private DATA_DIR under its original filename, then appends the managed tabs. The original seed is never modified or served to visitors. Existing account data is never replaced by the seed. If you have a previous live `Web49-Accounts.xlsx`, set ACCOUNTS_XLSX to that file or migrate it deliberately before switching. To use the owner’s exact workbook file on a local PC rather than the default server copy, back it up, then set ACCOUNTS_XLSX to its existing absolute path before starting. An explicitly configured nonexistent file is rejected. The app preserves the original blank Sheet1 and creates three managed tabs (Web49 Accounts, Web49 Login History and Web49 OTP) within that same workbook and preserves other tabs. Use an ordinary .xlsx without advanced unsupported workbook objects. If a managed tab already exists with unexpected headers, startup refuses to overwrite it.
- The accounts tab stores email, salted scrypt password hash, registration timestamp, last successful login in UTC and IST, and session version. The history tab records each registration and successful sign-in. OTP records are hashed, and used records are removed immediately and expired records on subsequent successful workbook writes. The actual password and OTP are never written to Excel or logs. Plaintext passwords are not recoverable. Backups still contain private account information and must be protected.
- The workbook is only a low-volume, single-instance solution. The server loads its data into memory and serializes writes to disk atomically. Do not open/edit the active workbook while the server is running; download a private backup copy for review, or stop the server before manual edits. Do not commit the populated runtime workbook to GitHub, put it in the web directory or share it publicly. Only the blank seed is included in the source package; do not edit the seed or replace it with live records. Restrict server file permissions and keep encrypted backups.
- Existing legacy Excel credentials are not imported automatically. Do not copy plaintext passwords into the managed password_hash field. Existing customers can register with email verification or be migrated using a separate verified reset process.
- The browser's recent-order list is scoped to each authenticated account on that device; it is not an account-wide synchronised order history. Old anonymous orders and recent-order lists remain accessible only to the owner where applicable, pending a deliberate migration.

### Using the existing Excel file on your Windows PC

When the Web49 server runs on your own PC, you can connect it directly to the original file. Close Excel before running the server. In PowerShell, from the Web49 folder:

```powershell
$env:ACCOUNTS_XLSX = "C:\Users\YOUR-NAME\Documents\WEB49 USERS.xlsx"
$env:PYTHON_BIN = "python"
npm run dev
```

Replace the example path with the actual file path. If you deploy to hosting instead, upload your workbook to the **private persistent server volume**, configure its server path, and review downloaded backup copies. Hosting does not automatically write to your PC's Excel file. Never expose the workbook through a public URL.

## Deploy with Railway and the Brevo HTTPS API (v2.4)

1. Connect the GitHub repository to one Railway service and deploy using the Dockerfile at the repository root.
2. Attach a persistent volume with mount path `/data`. Never delete this volume when updating code. The blank seed workbook only initializes a new volume.
3. Under Settings > Networking, generate a public HTTPS domain; use target port 8080. The app can use Railway's automatically supplied RAILWAY_PUBLIC_DOMAIN, or explicitly set PUBLIC_ORIGIN to the exact HTTPS address with no trailing slash.
4. Set the following private service variables, then deploy:

| Variable | Value |
| --- | --- |
| PORT | 8080 |
| DATA_DIR | /data |
| ADMIN_KEY | Generate a unique random secret (at least 32 characters) |
| AUTH_SECRET | Generate a different unique random secret (at least 32 characters; keep it stable) |
| BREVO_API_KEY | The restricted API key generated in your Brevo account |
| BREVO_SENDER_EMAIL | websitesss49@gmail.com (verify in Brevo first) |

Never commit these values to GitHub. Seal the sensitive variables in Railway. If API access is blocked by Brevo's separate API IP policy, authorize only a verified outbound server IP, not arbitrary addresses. Static outbound IPs are a Railway Pro feature; an enforced allowlist on a changing IP may require a different hosting plan or provider.

Web49 prefers BREVO_API_KEY when supplied, sending over HTTPS port 443. The original SMTP adapter remains available for local Windows testing and for SMTP-enabled hosts; it is not needed on Railway Free/Hobby. The API credentials must be private and the Brevo sender must be verified. Test a new registration and password reset after deployment. Tests use mocks, not real Brevo credentials.

## Configure real email delivery

On Windows, if python3 is unavailable, use `python -m pip install -r requirements.txt` and set PYTHON_BIN to `python`.

Set these as **private** server environment variables before accepting registrations:

- SMTP_HOST: your approved email provider's SMTP server.
- SMTP_PORT: 587 for STARTTLS or 465 for implicit TLS.
- SMTP_USER and SMTP_PASS: your SMTP credentials (an application-specific password or provider-issued SMTP credential, not a password in the source code).
- SMTP_FROM: your approved sender address (defaults to SMTP_USER).
- PYTHON_BIN: optional Python executable path, defaults to python3.

Use the SMTP settings provided by your chosen email provider. The backend requires encrypted SMTP and validates server certificates. The live app will not show OTPs in the browser and will not bypass verification if email fails. Test actual inbox delivery and password reset against your configured account before launch; review provider sending limits, domain authentication and transactional-email policies. Protect the workbook and document a customer data retention/deletion policy. A reverse proxy or hosting service should provide HTTPS, request rate limiting, and secure access to the persistent disk.

For local setup, use shell environment variables or create a private .env file based on .env.example (never commit secrets) and run `npm run build` followed by `node --env-file=.env scripts/server.mjs --dev`. Keep the local server private.

## Operating the checkout

- Creating a site saves a draft. Edit works while the original form remains open. Customers should save their order link before leaving to pay. Only the owning authenticated account or the authorized owner payment queue can access a draft; the owning account can access its order. Existing orders made before authentication have no account ID and require a deliberate verified migration before customers can access them. Customers can return to checkout from their account-specific recent orders on the same browser or by retaining the order link and signing in.
- Scanning the original QR requires entering the exact amount. The UPI app link requests the plan price. The expected recipient is Vedant Yogesh Khatavkar. Never ask customers for a UPI PIN or OTP.
- Customers submit a 12-digit UPI reference. The public link and download unlock only after owner approval. There is no bank webhook, automated refund or payment notification. Check /manage regularly.
- Open /manage on your deployed domain and enter ADMIN_KEY. Check the amount and UPI reference directly against a successful deposit in your account. Inspect the draft before confirming publication. Use Request corrected reference if a number is incorrect. The customer can correct it on the same order without paying again.
- If the mobile payment app does not open, save the original QR and select it in a supported UPI app or scan it from another device. Customers should contact the owner with their order ID for a missing or nonstandard reference.
- Keep web/phonepe.png and web/payment-uri.txt matched when changing recipients. The displayed name, support address and team details are in web/index.html and web/app.js. This source includes public contact information and the payment destination. Review those assets before publishing the repository.

## GitHub handoff

Extract the archive and add the contents of Web49 to the root of your new repository. Include the dotfiles. Do not commit secrets, data directories or customer orders. The source includes web assets, the web server, checkout logic, tests and deployment configuration. Run npm test before each deployment.
