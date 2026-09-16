import React, { useEffect, useMemo, useState } from "react";
import { createRoot } from "react-dom/client";
import {
  BrowserRouter,
  Routes,
  Route,
  Link,
  useNavigate,
} from "react-router-dom";
import { api, money, imageSrc } from "./api";
import "./styles.css";

const initialCart = () => JSON.parse(localStorage.getItem("hh_cart") || "[]");

function App() {
  const [cart, setCart] = useState(initialCart);
  useEffect(
    () => localStorage.setItem("hh_cart", JSON.stringify(cart)),
    [cart],
  );
  const add = (p) =>
    setCart((c) => {
      const x = c.find((i) => i._id === p._id);
      return x
        ? c.map((i) =>
            i._id === p._id
              ? {
                  ...i,
                  quantity: Math.min(i.quantity + 1, p.quantityAvailable),
                }
              : i,
          )
        : [...c, { product: p, quantity: 1 }];
    });
  const change = (id, quantity) =>
    setCart((c) =>
      quantity <= 0
        ? c.filter((i) => i.product._id !== id)
        : c.map((i) => (i.product._id === id ? { ...i, quantity } : i)),
    );
  return (
    <Routes>
      <Route
        path="*"
        element={<Store cart={cart} add={add} change={change} />}
      />
      <Route path="/admin/*" element={<AdminApp />} />
    </Routes>
  );
}

function Header({ count, onCart }) {
  return (
    <header className="header">
      <Link to="/" className="brand">
        <span>✿</span> Handmade Haven
      </Link>
      <nav>
        <a href="#shop">Shop</a>
        <a href="#about">About</a>
        <Link to="/admin">Admin</Link>
        <button className="cartBtn" onClick={onCart}>
          Cart <b>{count}</b>
        </button>
      </nav>
    </header>
  );
}

function Store({ cart, add, change }) {
  const [products, setProducts] = useState([]);
  const [showCart, setShowCart] = useState(false);
  const [checkout, setCheckout] = useState(false);
  const [query, setQuery] = useState("");
  useEffect(() => {
    api("/api/products")
      .then(setProducts)
      .catch((e) => alert(e.message));
  }, []);
  const filtered = products.filter((p) =>
    `${p.name} ${p.category}`.toLowerCase().includes(query.toLowerCase()),
  );
  const total = cart.reduce((s, i) => s + i.product.price * i.quantity, 0);
  return (
    <>
      <Header
        count={cart.reduce((s, i) => s + i.quantity, 0)}
        onCart={() => setShowCart(true)}
      />
      <section className="hero">
        <div>
          <p className="eyebrow">HANDMADE • HEARTFELT • UNIQUE</p>
          <h1>
            Little things,
            <br />
            <em>made with love.</em>
          </h1>
          <p>
            Handcrafted keychains, flowers and charming gifts made to bring a
            little joy to everyday moments.
          </p>
          <a className="primary" href="#shop">
            Explore the collection →
          </a>
        </div>
        <div className="heroArt">
          <div className="flower">✿</div>
          <div className="heroCard">
            Made by hand
            <br />
            <strong>for someone special.</strong>
          </div>
        </div>
      </section>
      <section id="shop" className="section">
        <div className="sectionHead">
          <div>
            <p className="eyebrow">THE COLLECTION</p>
            <h2>Find your little favorite</h2>
          </div>
          <input
            className="search"
            placeholder="Search products..."
            value={query}
            onChange={(e) => setQuery(e.target.value)}
          />
        </div>
        <div className="grid">
          {filtered.map((p) => (
            <ProductCard key={p._id} p={p} onAdd={add} />
          ))}
        </div>
        {!filtered.length && (
          <div className="empty">No products match your search.</div>
        )}
      </section>
      <section id="about" className="about">
        <p className="eyebrow">WHY HANDMADE HAVEN</p>
        <h2>
          Thoughtful details.
          <br />A little more personal.
        </h2>
        <div className="features">
          <div>
            <span>♡</span>
            <h3>Made with care</h3>
            <p>Every piece is crafted with attention to tiny details.</p>
          </div>
          <div>
            <span>✦</span>
            <h3>Gift-ready charm</h3>
            <p>Pieces designed for birthdays, surprises and everyday smiles.</p>
          </div>
          <div>
            <span>♢</span>
            <h3>Small-batch magic</h3>
            <p>
              Fresh, limited-feel products rather than mass-produced sameness.
            </p>
          </div>
        </div>
      </section>
      <footer>
        © {new Date().getFullYear()} Handmade Haven · Handmade in India
      </footer>
      {showCart && (
        <CartDrawer
          cart={cart}
          change={change}
          total={total}
          close={() => setShowCart(false)}
          checkout={() => {
            setShowCart(false);
            setCheckout(true);
          }}
        />
      )}
      {checkout && (
        <Checkout
          cart={cart}
          total={total}
          onClose={() => setCheckout(false)}
          onClear={() => {
            localStorage.removeItem("hh_cart");
            location.reload();
          }}
        />
      )}
    </>
  );
}

function ProductCard({ p, onAdd }) {
  return (
    <article className="product">
      <div className="photo">
        <img src={imageSrc(p.imageUrl)} />
        {p.quantityAvailable <= p.reorderLevel && (
          <span className="badge">Low stock</span>
        )}
      </div>
      <div className="productInfo">
        <span className="category">{p.category}</span>
        <h3>{p.name}</h3>
        <p>{p.description}</p>
        <div className="productBottom">
          <strong>{money(p.price)}</strong>
          <button onClick={() => onAdd(p)} disabled={!p.quantityAvailable}>
            {p.quantityAvailable ? "Add to cart" : "Sold out"}
          </button>
        </div>
      </div>
    </article>
  );
}

function CartDrawer({ cart, change, total, close, checkout }) {
  return (
    <div className="overlay">
      <aside className="drawer">
        <div className="drawerHead">
          <h2>Your cart</h2>
          <button onClick={close}>×</button>
        </div>
        {cart.length ? (
          <>
            {cart.map((i) => (
              <div className="cartItem" key={i.product._id}>
                <img src={imageSrc(i.product.imageUrl)} />
                <div>
                  <h4>{i.product.name}</h4>
                  <p>{money(i.product.price)}</p>
                  <div className="qty">
                    <button
                      onClick={() => change(i.product._id, i.quantity - 1)}
                    >
                      −
                    </button>
                    <span>{i.quantity}</span>
                    <button
                      onClick={() =>
                        change(
                          i.product._id,
                          Math.min(i.quantity + 1, i.product.quantityAvailable),
                        )
                      }
                    >
                      +
                    </button>
                  </div>
                </div>
              </div>
            ))}
            <div className="cartTotal">
              <span>Total</span>
              <strong>{money(total)}</strong>
            </div>
            <button className="primary full" onClick={checkout}>
              Checkout →
            </button>
          </>
        ) : (
          <div className="empty">Your cart is empty.</div>
        )}
      </aside>
    </div>
  );
}

function Checkout({ cart, total, onClose, onClear }) {
  const [form, setForm] = useState({
    name: "",
    email: "",
    phone: "",
    address: "",
    city: "Faridabad",
    state: "Haryana",
    pincode: "",
    paymentMethod: "COD",
  });
  const [busy, setBusy] = useState(false);
  const [done, setDone] = useState(null);
  const update = (e) => setForm({ ...form, [e.target.name]: e.target.value });
  const submit = async (e) => {
    e.preventDefault();
    setBusy(true);
    try {
      const payload = {
        customer: {
          name: form.name,
          email: form.email,
          phone: form.phone,
          address: form.address,
          city: form.city,
          state: form.state,
          pincode: form.pincode,
        },
        items: cart.map((i) => ({
          productId: i.product._id,
          quantity: i.quantity,
        })),
        paymentMethod: form.paymentMethod,
      };
      const r = await api("/api/orders", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload),
      });
      if (form.paymentMethod === "COD") {
        setDone(r.order);
        return;
      }
      if (!window.Razorpay)
        throw new Error(
          "Razorpay checkout script is not loaded. Use COD or check the setup.",
        );
      const rp = new window.Razorpay({
        key: r.razorpay.keyId,
        amount: r.razorpay.amount,
        currency: r.razorpay.currency,
        name: "Handmade Haven",
        description: "Handmade Haven order",
        order_id: r.razorpay.orderId,
        prefill: { name: form.name, email: form.email, contact: form.phone },
        theme: { color: "#9c675d" },
        handler: async (response) => {
          try {
            const v = await api("/api/orders/verify-payment", {
              method: "POST",
              headers: { "Content-Type": "application/json" },
              body: JSON.stringify({ orderId: r.order._id, ...response }),
            });
            setDone(v.order);
          } catch (err) {
            alert(err.message);
          }
        },
        modal: {
          ondismiss: () =>
            api("/api/orders/cancel-payment", {
              method: "POST",
              headers: { "Content-Type": "application/json" },
              body: JSON.stringify({ orderId: r.order._id }),
            }).catch(() => {}),
        },
      });
      rp.open();
    } catch (err) {
      alert(err.message);
    } finally {
      setBusy(false);
    }
  };
  if (done)
    return (
      <div className="overlay">
        <div className="success">
          <div className="successIcon">✓</div>
          <p className="eyebrow">ORDER CONFIRMED</p>
          <h2>Thank you, {done.customer.name.split(" ")[0]}!</h2>
          <p>
            Your order <strong>{done.orderNumber}</strong> has been placed for{" "}
            {money(done.totalAmount)}.
          </p>
          <button className="primary" onClick={onClear}>
            Continue shopping
          </button>
        </div>
      </div>
    );
  return (
    <div className="overlay">
      <div className="checkout">
        <div className="drawerHead">
          <h2>Checkout</h2>
          <button onClick={onClose}>×</button>
        </div>
        <div className="checkoutGrid">
          <form onSubmit={submit}>
            <div className="formGrid">
              {[
                ["name", "Full name"],
                ["email", "Email"],
                ["phone", "Phone"],
                ["pincode", "PIN code"],
                ["city", "City"],
                ["state", "State"],
              ].map(([n, l]) => (
                <label key={n}>
                  {l}
                  <input name={n} required value={form[n]} onChange={update} />
                </label>
              ))}
            </div>
            <label>
              Address
              <textarea
                name="address"
                required
                value={form.address}
                onChange={update}
              />
            </label>
            <div className="payment">
              <label>
                <input
                  type="radio"
                  name="paymentMethod"
                  value="COD"
                  checked={form.paymentMethod === "COD"}
                  onChange={update}
                />{" "}
                Cash on Delivery
              </label>
              <label>
                <input
                  type="radio"
                  name="paymentMethod"
                  value="RAZORPAY"
                  checked={form.paymentMethod === "RAZORPAY"}
                  onChange={update}
                />{" "}
                Online payment (Razorpay)
              </label>
            </div>
            <button className="primary full" disabled={busy}>
              {busy
                ? "Processing..."
                : `Place order · ${money(total + (total >= 999 ? 0 : 79))}`}
            </button>
          </form>
          <div className="summary">
            <h3>Order summary</h3>
            {cart.map((i) => (
              <div className="sumItem" key={i.product._id}>
                <span>
                  {i.product.name} × {i.quantity}
                </span>
                <b>{money(i.product.price * i.quantity)}</b>
              </div>
            ))}
            <hr />
            <div className="sumItem">
              <span>Shipping</span>
              <b>{total >= 999 ? "Free" : money(79)}</b>
            </div>
            <div className="sumTotal">
              <span>Total</span>
              <b>{money(total + (total >= 999 ? 0 : 79))}</b>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}



// function AdminApp() {
//   const [token, setToken] = useState(localStorage.getItem("hh_admin"));
//   return token ? (
//     <AdminDashboard
//       token={token}
//       logout={() => {
//         localStorage.removeItem("hh_admin");
//         setToken(null);
//       }}
//     />
//   ) : (
//     <AdminLogin
//       onLogin={(t) => {
//         localStorage.setItem("hh_admin", t);
//         setToken(t);
//       }}
//     />
//   );
// }


function AdminApp(){
  const navigate = useNavigate();
  const [token,setToken] = useState(localStorage.getItem('hh_admin'));

  // const logout = () => {
  //   localStorage.removeItem('hh_admin');
  //   setToken(null);
  //   navigate('/', { replace: true });
  // };


  const logout = () => {
    localStorage.removeItem('hh_admin');
    window.location.href = 'http://localhost:5173/';
  };

  return token
    ? <AdminDashboard token={token} logout={logout}/>
    : <AdminLogin onLogin={t=>{
        localStorage.setItem('hh_admin',t);
        setToken(t);
      }}/>;
}

function AdminLogin({ onLogin }) {
  const [email, setEmail] = useState("admin@handmadehaven.local");
  const [password, setPassword] = useState("ChangeMe123!");
  const [busy, setBusy] = useState(false);
  return (
    <div className="adminLogin">
      <div className="loginBox">
        <Link to="/" className="brand">
          ✿ Handmade Haven
        </Link>
        <p className="eyebrow">ADMIN PANEL</p>
        <h1>Welcome back</h1>
        <form
          onSubmit={async (e) => {
            e.preventDefault();
            setBusy(true);
            try {
              const r = await api("/api/admin/login", {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ email, password }),
              });
              onLogin(r.token);
            } catch (err) {
              alert(err.message);
            } finally {
              setBusy(false);
            }
          }}
        >
          <label>
            Email
            <input value={email} onChange={(e) => setEmail(e.target.value)} />
          </label>
          <label>
            Password
            <input
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
            />
          </label>
          <button className="primary full">
            {busy ? "Signing in..." : "Sign in"}
          </button>
        </form>
      </div>
    </div>
  );
}
function AdminDashboard({ token, logout }) {
  const headers = { Authorization: `Bearer ${token}` };
  const [tab, setTab] = useState("dashboard");
  const [stats, setStats] = useState({});
  const [products, setProducts] = useState([]);
  const [orders, setOrders] = useState([]);
  const [editing, setEditing] = useState(null);
  const load = () =>
    Promise.all([
      api("/api/admin/stats", { headers }),
      api("/api/products?admin=true", { headers }),
      api("/api/admin/orders", { headers }),
    ])
      .then(([s, p, o]) => {
        setStats(s);
        setProducts(p);
        setOrders(o);
      })
      .catch((e) => {
        alert(e.message);
        if (/token/i.test(e.message)) logout();
      });
  useEffect(load, []);
  return (
    <div className="admin">
      <aside className="adminSide">
        <Link to="/" className="brand">
          ✿ Handmade Haven
        </Link>
        <p>Store management</p>
        {[
          ["dashboard", "Dashboard"],
          ["products", "Products"],
          ["orders", "Orders"],
        ].map((x) => (
          <button
            className={tab === x[0] ? "active" : ""}
            onClick={() => setTab(x[0])}
            key={x[0]}
          >
            {x[1]}
          </button>
        ))}
        <button className="logout" onClick={logout}>
          Log out
        </button>
      </aside>
      <main className="adminMain">
        <div className="adminTop">
          <div>
            <p className="eyebrow">ADMIN PANEL</p>
            <h1>{tab[0].toUpperCase() + tab.slice(1)}</h1>
          </div>
          {tab === "products" && (
            <button className="primary" onClick={() => setEditing({})}>
              + Add product
            </button>
          )}
        </div>
        {tab === "dashboard" && (
          <>
            <div className="statGrid">
              {[
                ["Products", stats.products],
                ["Active", stats.activeProducts],
                ["Low stock", stats.lowStock],
                ["Orders", stats.orders],
                ["Paid revenue", money(stats.revenue)],
              ].map((x) => (
                <div className="stat" key={x[0]}>
                  <span>{x[0]}</span>
                  <strong>{x[1]}</strong>
                </div>
              ))}
            </div>
            <div className="panel">
              <h2>Low-stock products</h2>
              {products
                .filter(
                  (p) => p.isActive && p.quantityAvailable <= p.reorderLevel,
                )
                .map((p) => (
                  <div className="adminRow" key={p._id}>
                    <span>{p.name}</span>
                    <b>{p.quantityAvailable} left</b>
                  </div>
                ))}
              {!products.some(
                (p) => p.isActive && p.quantityAvailable <= p.reorderLevel,
              ) && <p className="muted">No low-stock products.</p>}
            </div>
          </>
        )}
        {tab === "products" && (
          <ProductAdmin
            products={products}
            token={token}
            reload={load}
            edit={setEditing}
          />
        )}{" "}
        {tab === "orders" && (
          <OrdersAdmin orders={orders} token={token} reload={load} />
        )}{" "}
        {editing !== null && (
          <ProductModal
            product={editing}
            token={token}
            close={() => setEditing(null)}
            reload={() => {
              setEditing(null);
              load();
            }}
          />
        )}
      </main>
    </div>
  );
}
function ProductAdmin({ products, token, reload, edit }) {
  return (
    <div className="panel table">
      <div className="tableHead">
        <span>Product</span>
        <span>SKU</span>
        <span>Price</span>
        <span>Stock</span>
        <span>Action</span>
      </div>
      {products.map((p) => (
        <div className="tableRow" key={p._id}>
          <span className="productMini">
            <img src={imageSrc(p.imageUrl)} />
            {p.name}
          </span>
          <span>{p.sku}</span>
          <span>{money(p.price)}</span>
          <span
            className={p.quantityAvailable <= p.reorderLevel ? "warning" : ""}
          >
            {p.quantityAvailable}
          </span>
          <span>
            <button className="small" onClick={() => edit(p)}>
              Edit
            </button>{" "}
            <button
              className="small danger"
              onClick={async () => {
                if (confirm("Remove this product from the storefront?")) {
                  await api("/api/products/" + p._id, {
                    method: "DELETE",
                    headers: { Authorization: `Bearer ${token}` },
                  });
                  reload();
                }
              }}
            >
              Remove
            </button>
          </span>
        </div>
      ))}
    </div>
  );
}
function OrdersAdmin({ orders, token, reload }) {
  const statuses = [
    "pending_payment",
    "confirmed",
    "packed",
    "shipped",
    "delivered",
    "cancelled",
  ];
  return (
    <div className="panel table">
      <div className="tableHead">
        <span>Order</span>
        <span>Customer</span>
        <span>Total</span>
        <span>Payment</span>
        <span>Status</span>
      </div>
      {orders.map((o) => (
        <div className="tableRow" key={o._id}>
          <span>
            <b>{o.orderNumber}</b>
            <small>{new Date(o.createdAt).toLocaleString("en-IN")}</small>
          </span>
          <span>
            {o.customer.name}
            <small>{o.customer.phone}</small>
          </span>
          <span>{money(o.totalAmount)}</span>
          <span>
            {o.paymentMethod}
            <small>{o.paymentStatus}</small>
          </span>
          <select
            value={o.orderStatus}
            onChange={async (e) => {
              await api("/api/admin/orders/" + o._id + "/status", {
                method: "PATCH",
                headers: {
                  Authorization: `Bearer ${token}`,
                  "Content-Type": "application/json",
                },
                body: JSON.stringify({ orderStatus: e.target.value }),
              });
              reload();
            }}
          >
            {statuses.map((s) => (
              <option key={s}>{s}</option>
            ))}
          </select>
        </div>
      ))}
    </div>
  );
}
function ProductModal({ product, token, close, reload }) {
  const [form, setForm] = useState({
    name: product.name || "",
    description: product.description || "",
    sku: product.sku || "",
    price: product.price ?? "",
    costPrice: product.costPrice ?? "",
    quantityAvailable: product.quantityAvailable ?? 0,
    reorderLevel: product.reorderLevel ?? 5,
    category: product.category || "Keychains",
    imageUrl: product.imageUrl || "",
  });
  const [file, setFile] = useState(null);
  const submit = async (e) => {
    e.preventDefault();
    const fd = new FormData();
    Object.entries(form).forEach(([k, v]) => fd.append(k, v));
    if (file) fd.append("image", file);
    try {
      await api(
        product._id ? "/api/products/" + product._id : "/api/products",
        {
          method: product._id ? "PUT" : "POST",
          headers: { Authorization: `Bearer ${token}` },
          body: fd,
        },
      );
      reload();
    } catch (err) {
      alert(err.message);
    }
  };
  return (
    <div className="overlay">
      <div className="modal">
        <div className="drawerHead">
          <h2>{product._id ? "Edit product" : "Add product"}</h2>
          <button onClick={close}>×</button>
        </div>
        <form onSubmit={submit}>
          <div className="formGrid">
            {[
              ["name", "Product name"],
              ["sku", "SKU"],
              ["price", "Price"],
              ["costPrice", "Cost price"],
              ["quantityAvailable", "Available quantity"],
              ["reorderLevel", "Reorder level"],
              ["category", "Category"],
            ].map(([n, l]) => (
              <label key={n}>
                {l}
                <input
                  required={n === "name" || n === "price"}
                  value={form[n]}
                  onChange={(e) => setForm({ ...form, [n]: e.target.value })}
                />
              </label>
            ))}
          </div>
          <label>
            Description
            <textarea
              value={form.description}
              onChange={(e) =>
                setForm({ ...form, description: e.target.value })
              }
            />
          </label>
          <label>
            Product image URL
            <input
              value={form.imageUrl}
              onChange={(e) => setForm({ ...form, imageUrl: e.target.value })}
            />
          </label>
          <label>
            Upload image
            <input
              type="file"
              accept="image/*"
              onChange={(e) => setFile(e.target.files[0])}
            />
          </label>
          <button className="primary full">Save product</button>
        </form>
      </div>
    </div>
  );
}

// Razorpay checkout script is loaded once for online payments.
const script = document.createElement("script");
script.src = "https://checkout.razorpay.com/v1/checkout.js";
document.head.appendChild(script);
createRoot(document.getElementById("root")).render(
  <BrowserRouter>
    <App />
  </BrowserRouter>,
);
