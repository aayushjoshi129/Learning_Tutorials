# Handmade Haven — MERN Ecommerce

A complete local ecommerce starter for a handmade-products business.

## Stack

- **MongoDB + Mongoose** — products, inventory, admins and orders
- **Express + Node.js** — REST API, authentication, image uploads and payments
- **React + Vite** — customer storefront and admin dashboard
- **Razorpay** — optional online payments; COD works without Razorpay keys

The seven product photos supplied for the original store are already included under `client/public/img/products/`.

## Folder structure

```text
handmade-haven-mern/
├── client/
│   ├── public/img/products/       # supplied product photos
│   ├── src/
│   │   ├── api.js
│   │   ├── main.jsx
│   │   └── styles.css
│   ├── index.html
│   ├── package.json
│   └── vite.config.js
├── server/
│   ├── models/                    # MongoDB/Mongoose models
│   ├── routes/                    # products, admin, orders
│   ├── middleware/auth.js
│   ├── seed/seed.js
│   ├── db.js
│   ├── server.js
│   └── uploads/                   # admin-uploaded product images
├── .env.example
├── package.json
└── README.md
```

## 1. Install prerequisites

Install:

1. **Node.js 20+** (Node 22 LTS is recommended).
2. **MongoDB Community Server 7/8** locally, OR create a free MongoDB Atlas cluster.
3. **MongoDB Compass** is optional but useful for viewing collections.

Check Node/npm:

```bash
node -v
npm -v
```

Check MongoDB if running locally:

```bash
mongosh
```

If using Atlas, you do not need the local MongoDB server.

## 2. Configure environment variables

Copy:

```text
.env.example  ->  .env
```

For local MongoDB, the default is:

```env
MONGODB_URI=mongodb://127.0.0.1:27017/handmade_haven
```

For Atlas, replace it with your Atlas connection string, for example:

```env
MONGODB_URI=mongodb+srv://USERNAME:PASSWORD@YOURCLUSTER.mongodb.net/handmade_haven?retryWrites=true&w=majority
```

Change these before real use:

```env
JWT_SECRET=use_a_long_random_secret
ADMIN_EMAIL=admin@handmadehaven.local
ADMIN_PASSWORD=ChangeMe123!
```

## 3. Install packages

From the project root:

```bash
npm install
cd client
npm install
cd ..
```

## 4. Seed MongoDB

Make sure `.env` exists first, then:

```bash
npm run seed
```

This creates/updates:

- admin account
- seven supplied products
- initial inventory quantities
- product categories as fields on products

Default admin credentials are the values in `.env`. With the supplied `.env.example`, they are:

```text
Email:    admin@handmadehaven.local
Password: ChangeMe123!
```

**Change the password before deploying publicly.**

## 5. Run in development

From the project root:

```bash
npm run dev
```

You will have:

- React/Vite: `http://localhost:5173`
- Express API: `http://localhost:8080`
- Admin: `http://localhost:5173/admin`

Vite proxies `/api` and `/uploads` to the Express server.

## 6. Run as one app on localhost:8080

Build React first:

```bash
npm run build
npm start
```

Open:

```text
http://localhost:8080
```

Admin:

```text
http://localhost:8080/admin
```

Health check:

```text
http://localhost:8080/health
```

## Admin features

The admin dashboard supports:

- admin login with JWT
- dashboard statistics
- add products
- edit products
- soft-remove products from storefront
- price
- cost price
- available quantity
- reorder level
- SKU
- category
- description
- image URL
- direct image upload
- inventory visibility
- low-stock warnings
- order listing
- order-status updates

Product uploads are handled as `multipart/form-data` by Multer. The image is saved to `server/uploads/` and the resulting `/uploads/...` path is stored in MongoDB.

## Customer features

- responsive storefront
- real supplied product images
- search
- cart stored in browser localStorage
- stock-aware cart quantities
- customer/address checkout
- COD
- Razorpay online payment
- order creation and confirmation
- shipping fee: ₹79 below ₹999; free shipping at/above ₹999

## Razorpay setup

Razorpay is optional.

Without Razorpay keys, **COD remains available** and the online-payment option will return a configuration error.

For testing, put Razorpay **Test Mode** keys in `.env`:

```env
RAZORPAY_KEY_ID=rzp_test_xxxxxxxxx
RAZORPAY_KEY_SECRET=xxxxxxxxxxxxxxxx
```

Restart the server after changing `.env`.

The implementation creates a Razorpay Order server-side and verifies the returned payment signature server-side. Never put `RAZORPAY_KEY_SECRET` in React/client code.

## MongoDB collections

The app uses Mongoose models that create collections as needed:

- `products`
- `admins`
- `orders`

Order documents contain customer details, order items, totals, payment method/status, Razorpay IDs/signature and order status.

Inventory is kept directly on each product (`quantityAvailable`, `reorderLevel`) for a simple single-store architecture. This can later be expanded into a separate inventory/stock-movement collection if you need warehouse-level auditing.

## Important production note about inventory

The checkout code validates and decrements stock inside a MongoDB transaction. MongoDB transactions require a replica set deployment. MongoDB Atlas supports this. For a local production-like setup, run MongoDB as a replica set rather than a plain standalone server.

For a simple local demo, the seed/store flow is fine, but if transactions fail with a message about transactions or replica sets, configure MongoDB as a replica set or use Atlas.

## Changing products

You do not need to edit the source code to manage normal products.

1. Open `/admin`.
2. Log in.
3. Go to **Products**.
4. Add/edit/remove products.
5. Set price and quantity.
6. Upload an image or provide an image URL.

The database is MongoDB, so all product changes persist across server restarts.

## Troubleshooting

### `MongoDB connection failed`

Check:

- MongoDB is running, or Atlas is reachable.
- `MONGODB_URI` is correct.
- Atlas Network Access allows your IP.
- Atlas database username/password are correct.

### `Product name and price are required`

The admin form sends the product fields explicitly as multipart form data. Make sure you are using this MERN version and not the old Hatchable implementation.

### Razorpay does not open

Check:

- Razorpay Test keys are in `.env`.
- Server was restarted after editing `.env`.
- Browser has internet access for the Razorpay checkout script.
- You are testing with Test Mode credentials.

### Images do not appear

Seeded images are in:

```text
client/public/img/products/
```

Uploaded admin images are in:

```text
server/uploads/
```

When using `npm start`, run `npm run build` after changing frontend code.

## Suggested production deployment

For a real public store, use:

- MongoDB Atlas
- a Node/Express host or container
- a static/Node-compatible frontend deployment
- HTTPS
- Razorpay Live Mode after testing
- a strong JWT secret
- a strong admin password
- proper CORS and rate limiting
- cloud object storage for product images rather than local disk
- backups and monitoring

Do not commit `.env` or payment secrets to Git.
