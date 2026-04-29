#!/bin/bash
cd ~/freshcart-ai/frontend

# Create directories
mkdir -p src/components src/pages


cat > src/api.js << 'FILEEOF'
import axios from 'axios';

const api = axios.create({
  baseURL: '/api',
});

export const getProducts = (params = {}) => api.get('/products', { params });
export const getProduct = (id) => api.get(`/products/${id}`);
export const getCategories = () => api.get('/products/categories');
export const getCart = (userId) => api.get(`/cart/${userId}`);
export const addToCart = (userId, item) => api.post(`/cart/${userId}/add`, item);
export const removeFromCart = (userId, productId) => api.delete(`/cart/${userId}/remove/${productId}`);
export const createOrder = (order) => api.post('/orders', order);
export const getUserOrders = (userId) => api.get(`/orders/user/${userId}`);

export default api;

FILEEOF
echo "Created src/api.js"

cat > src/main.jsx << 'FILEEOF'
import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import './index.css'
import App from './App.jsx'

createRoot(document.getElementById('root')).render(
  <StrictMode>
    <App />
  </StrictMode>,
)

FILEEOF
echo "Created src/main.jsx"

cat > src/App.jsx << 'FILEEOF'
import { useState, useEffect } from 'react';
import { BrowserRouter as Router, Routes, Route } from 'react-router-dom';
import Navbar from './components/Navbar';
import HomePage from './pages/HomePage';
import CategoryPage from './pages/CategoryPage';
import CartSidebar from './components/CartSidebar';
import OrdersPage from './pages/OrdersPage';
import { getCart, addToCart, removeFromCart } from './api';

const USER_ID = 'guest-user-001';

function App() {
  const [cart, setCart] = useState({ items: [] });
  const [cartOpen, setCartOpen] = useState(false);
  const [notification, setNotification] = useState('');

  useEffect(() => {
    fetchCart();
  }, []);

  const fetchCart = async () => {
    try {
      const res = await getCart(USER_ID);
      setCart(res.data);
    } catch (err) {
      console.error('Failed to fetch cart', err);
    }
  };

  const handleAddToCart = async (product) => {
    try {
      const res = await addToCart(USER_ID, {
        productId: product.id,
        name: product.name,
        price: product.price,
        quantity: 1,
        image: product.image,
      });
      setCart(res.data);
      setNotification(`${product.name} added to cart`);
      setTimeout(() => setNotification(''), 2000);
    } catch (err) {
      console.error('Failed to add to cart', err);
    }
  };

  const handleRemoveFromCart = async (productId) => {
    try {
      const res = await removeFromCart(USER_ID, productId);
      setCart(res.data);
    } catch (err) {
      console.error('Failed to remove from cart', err);
    }
  };

  const cartCount = cart.items?.reduce((sum, i) => sum + i.quantity, 0) || 0;
  const cartTotal = cart.items?.reduce((sum, i) => sum + i.price * i.quantity, 0) || 0;

  return (
    <Router>
      <div className="min-h-screen bg-gray-50">
        <Navbar cartCount={cartCount} onCartClick={() => setCartOpen(true)} />

        {notification && (
          <div className="fixed top-16 right-4 z-50 bg-green-600 text-white px-4 py-2 rounded-lg shadow-lg text-sm animate-fade-in">
            {notification}
          </div>
        )}

        <main className="max-w-7xl mx-auto px-4 py-6">
          <Routes>
            <Route path="/" element={<HomePage onAddToCart={handleAddToCart} />} />
            <Route path="/category/:categoryId" element={<CategoryPage onAddToCart={handleAddToCart} />} />
            <Route path="/orders" element={<OrdersPage userId={USER_ID} />} />
          </Routes>
        </main>

        <CartSidebar
          open={cartOpen}
          onClose={() => setCartOpen(false)}
          items={cart.items || []}
          total={cartTotal}
          onRemove={handleRemoveFromCart}
          userId={USER_ID}
          onOrderPlaced={() => { fetchCart(); setCartOpen(false); }}
        />
      </div>
    </Router>
  );
}

export default App;

FILEEOF
echo "Created src/App.jsx"

cat > src/components/Navbar.jsx << 'FILEEOF'
import { Link } from 'react-router-dom';

export default function Navbar({ cartCount, onCartClick }) {
  return (
    <nav className="bg-white border-b border-gray-200 sticky top-0 z-40">
      <div className="max-w-7xl mx-auto px-4 h-14 flex items-center justify-between">
        <Link to="/" className="flex items-center gap-2">
          <div className="w-8 h-8 bg-green-600 rounded-lg flex items-center justify-center">
            <svg className="w-5 h-5 text-white" fill="none" viewBox="0 0 24 24" stroke="currentColor" strokeWidth={2}>
              <path strokeLinecap="round" strokeLinejoin="round" d="M3 3h2l.4 2M7 13h10l4-8H5.4M7 13L5.4 5M7 13l-2.293 2.293c-.63.63-.184 1.707.707 1.707H17m0 0a2 2 0 100 4 2 2 0 000-4zm-8 2a2 2 0 100 4 2 2 0 000-4z" />
            </svg>
          </div>
          <span className="text-lg font-semibold text-gray-900">FreshCart AI</span>
        </Link>

        <div className="hidden md:flex items-center gap-6 text-sm text-gray-600">
          <Link to="/" className="hover:text-gray-900">Home</Link>
          <Link to="/category/fruits" className="hover:text-gray-900">Fruits</Link>
          <Link to="/category/vegetables" className="hover:text-gray-900">Vegetables</Link>
          <Link to="/category/dairy" className="hover:text-gray-900">Dairy</Link>
          <Link to="/category/meat" className="hover:text-gray-900">Meat</Link>
          <Link to="/category/pantry" className="hover:text-gray-900">Pantry</Link>
          <Link to="/orders" className="hover:text-gray-900">My Orders</Link>
        </div>

        <button
          onClick={onCartClick}
          className="relative flex items-center gap-1 text-gray-600 hover:text-gray-900"
        >
          <svg className="w-6 h-6" fill="none" viewBox="0 0 24 24" stroke="currentColor" strokeWidth={1.5}>
            <path strokeLinecap="round" strokeLinejoin="round" d="M15.75 10.5V6a3.75 3.75 0 10-7.5 0v4.5m11.356-1.993l1.263 12c.07.665-.45 1.243-1.119 1.243H4.25a1.125 1.125 0 01-1.12-1.243l1.264-12A1.125 1.125 0 015.513 7.5h12.974c.576 0 1.059.435 1.119 1.007zM8.625 10.5a.375.375 0 11-.75 0 .375.375 0 01.75 0zm7.5 0a.375.375 0 11-.75 0 .375.375 0 01.75 0z" />
          </svg>
          {cartCount > 0 && (
            <span className="absolute -top-2 -right-2 bg-green-600 text-white text-xs w-5 h-5 rounded-full flex items-center justify-center font-medium">
              {cartCount}
            </span>
          )}
        </button>
      </div>
    </nav>
  );
}

FILEEOF
echo "Created src/components/Navbar.jsx"

cat > src/components/ProductCard.jsx << 'FILEEOF'
const EMOJI_MAP = {
  'fruits': '🍎',
  'vegetables': '🥬',
  'dairy': '🥛',
  'meat': '🥩',
  'bakery': '🍞',
  'pantry': '🫙',
  'beverages': '🥤',
};

export default function ProductCard({ product, onAddToCart }) {
  const emoji = EMOJI_MAP[product.categoryId] || '🛒';

  return (
    <div className="bg-white rounded-xl border border-gray-200 overflow-hidden hover:shadow-md transition-shadow">
      <div className="h-36 bg-gray-50 flex items-center justify-center text-5xl">
        {emoji}
      </div>
      <div className="p-4">
        {product.brand && (
          <p className="text-xs text-gray-400 mb-1">{product.brand}</p>
        )}
        <h3 className="text-sm font-medium text-gray-900 mb-1">{product.name}</h3>
        <p className="text-xs text-gray-500 mb-3">{product.weight}</p>
        <div className="flex items-center justify-between">
          <span className="text-base font-semibold text-gray-900">
            ${product.price.toFixed(2)}
          </span>
          <button
            onClick={() => onAddToCart(product)}
            className="w-8 h-8 bg-green-600 hover:bg-green-700 text-white rounded-full flex items-center justify-center transition-colors text-lg leading-none"
          >
            +
          </button>
        </div>
        {product.tags?.length > 0 && (
          <div className="flex flex-wrap gap-1 mt-2">
            {product.tags.slice(0, 2).map((tag) => (
              <span key={tag} className="text-xs bg-green-50 text-green-700 px-2 py-0.5 rounded-full">
                {tag}
              </span>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}

FILEEOF
echo "Created src/components/ProductCard.jsx"

cat > src/components/CartSidebar.jsx << 'FILEEOF'
import { useState } from 'react';
import { createOrder } from '../api';

export default function CartSidebar({ open, onClose, items, total, onRemove, userId, onOrderPlaced }) {
  const [placing, setPlacing] = useState(false);

  const handleCheckout = async () => {
    if (items.length === 0) return;
    setPlacing(true);
    try {
      await createOrder({
        userId,
        items: items.map((i) => ({
          productId: i.productId,
          name: i.name,
          price: i.price,
          quantity: i.quantity,
        })),
        deliveryAddress: '123 Main St, Abilene, TX',
        totalAmount: total,
      });
      onOrderPlaced();
    } catch (err) {
      console.error('Failed to place order', err);
    } finally {
      setPlacing(false);
    }
  };

  return (
    <>
      {open && (
        <div className="fixed inset-0 bg-black/30 z-40" onClick={onClose} />
      )}
      <div
        className={`fixed top-0 right-0 h-full w-96 bg-white shadow-xl z-50 transform transition-transform duration-300 ${
          open ? 'translate-x-0' : 'translate-x-full'
        }`}
      >
        <div className="flex items-center justify-between p-4 border-b">
          <h2 className="text-lg font-semibold">Your Cart</h2>
          <button onClick={onClose} className="text-gray-400 hover:text-gray-600 text-2xl leading-none">
            &times;
          </button>
        </div>

        <div className="flex-1 overflow-y-auto p-4 space-y-3" style={{ maxHeight: 'calc(100vh - 200px)' }}>
          {items.length === 0 ? (
            <div className="text-center py-12 text-gray-400">
              <svg className="w-12 h-12 mx-auto mb-3 text-gray-300" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={1} d="M3 3h2l.4 2M7 13h10l4-8H5.4M7 13L5.4 5M7 13l-2.293 2.293c-.63.63-.184 1.707.707 1.707H17m0 0a2 2 0 100 4 2 2 0 000-4zm-8 2a2 2 0 100 4 2 2 0 000-4z" />
              </svg>
              <p className="text-sm">Your cart is empty</p>
            </div>
          ) : (
            items.map((item) => (
              <div key={item.productId} className="flex items-center gap-3 p-3 bg-gray-50 rounded-lg">
                <div className="flex-1">
                  <p className="text-sm font-medium text-gray-900">{item.name}</p>
                  <p className="text-xs text-gray-500">Qty: {item.quantity}</p>
                </div>
                <p className="text-sm font-semibold text-gray-900">
                  ${(item.price * item.quantity).toFixed(2)}
                </p>
                <button
                  onClick={() => onRemove(item.productId)}
                  className="text-gray-400 hover:text-red-500 text-lg leading-none"
                >
                  &times;
                </button>
              </div>
            ))
          )}
        </div>

        {items.length > 0 && (
          <div className="border-t p-4 space-y-3">
            <div className="flex justify-between text-base font-semibold">
              <span>Total</span>
              <span>${total.toFixed(2)}</span>
            </div>
            <button
              onClick={handleCheckout}
              disabled={placing}
              className="w-full bg-green-600 hover:bg-green-700 disabled:bg-green-400 text-white py-3 rounded-lg font-medium transition-colors"
            >
              {placing ? 'Placing order...' : 'Place Order'}
            </button>
          </div>
        )}
      </div>
    </>
  );
}

FILEEOF
echo "Created src/components/CartSidebar.jsx"

cat > src/pages/HomePage.jsx << 'FILEEOF'
import { useState, useEffect } from 'react';
import { Link } from 'react-router-dom';
import { getProducts, getCategories } from '../api';
import ProductCard from '../components/ProductCard';

const CATEGORY_ICONS = {
  fruits: { emoji: '🍎', bg: 'bg-red-50' },
  vegetables: { emoji: '🥬', bg: 'bg-green-50' },
  dairy: { emoji: '🥛', bg: 'bg-blue-50' },
  meat: { emoji: '🥩', bg: 'bg-orange-50' },
  bakery: { emoji: '🍞', bg: 'bg-amber-50' },
  pantry: { emoji: '🫙', bg: 'bg-yellow-50' },
  beverages: { emoji: '🥤', bg: 'bg-cyan-50' },
};

export default function HomePage({ onAddToCart }) {
  const [products, setProducts] = useState([]);
  const [categories, setCategories] = useState([]);
  const [searchQuery, setSearchQuery] = useState('');
  const [searchResults, setSearchResults] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    Promise.all([getProducts(), getCategories()])
      .then(([prodRes, catRes]) => {
        setProducts(prodRes.data.products);
        setCategories(catRes.data.categories);
      })
      .catch(console.error)
      .finally(() => setLoading(false));
  }, []);

  const handleSearch = async (e) => {
    e.preventDefault();
    if (!searchQuery.trim()) {
      setSearchResults(null);
      return;
    }
    try {
      const res = await getProducts({ search: searchQuery });
      setSearchResults(res.data.products);
    } catch (err) {
      console.error(err);
    }
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center py-20">
        <div className="w-8 h-8 border-3 border-green-600 border-t-transparent rounded-full animate-spin" />
      </div>
    );
  }

  return (
    <div>
      {/* Hero */}
      <div className="text-center mb-8">
        <h1 className="text-3xl font-bold text-gray-900 mb-2">Fresh groceries, delivered fast</h1>
        <p className="text-gray-500 mb-5">Search for products or browse by category</p>
        <form onSubmit={handleSearch} className="max-w-lg mx-auto flex gap-2">
          <input
            type="text"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            placeholder='Try: "chicken breast" or "organic"'
            className="flex-1 px-4 py-2.5 border border-gray-300 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-green-500 focus:border-transparent"
          />
          <button
            type="submit"
            className="px-5 py-2.5 bg-green-600 hover:bg-green-700 text-white rounded-lg text-sm font-medium transition-colors"
          >
            Search
          </button>
        </form>
        <div className="mt-2">
          <span className="inline-flex items-center gap-1 text-xs text-green-700 bg-green-50 px-3 py-1 rounded-full">
            <svg className="w-3 h-3" fill="currentColor" viewBox="0 0 20 20">
              <path fillRule="evenodd" d="M11.3 1.046A1 1 0 0112 2v5h4a1 1 0 01.82 1.573l-7 10A1 1 0 018 18v-5H4a1 1 0 01-.82-1.573l7-10a1 1 0 011.12-.38z" clipRule="evenodd" />
            </svg>
            AI-powered search coming in Phase 3
          </span>
        </div>
      </div>

      {/* Search Results */}
      {searchResults !== null && (
        <div className="mb-8">
          <div className="flex items-center justify-between mb-4">
            <h2 className="text-lg font-semibold text-gray-900">
              Search results for "{searchQuery}" ({searchResults.length})
            </h2>
            <button
              onClick={() => { setSearchResults(null); setSearchQuery(''); }}
              className="text-sm text-green-600 hover:text-green-700"
            >
              Clear search
            </button>
          </div>
          {searchResults.length === 0 ? (
            <p className="text-gray-500 text-center py-8">No products found. Try a different search term.</p>
          ) : (
            <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-4 xl:grid-cols-5 gap-4">
              {searchResults.map((p) => (
                <ProductCard key={p.id} product={p} onAddToCart={onAddToCart} />
              ))}
            </div>
          )}
        </div>
      )}

      {/* Categories */}
      {searchResults === null && (
        <>
          <div className="grid grid-cols-3 md:grid-cols-4 lg:grid-cols-7 gap-3 mb-8">
            {categories.map((cat) => {
              const icon = CATEGORY_ICONS[cat.categoryId] || { emoji: '📦', bg: 'bg-gray-50' };
              return (
                <Link
                  key={cat.categoryId}
                  to={`/category/${cat.categoryId}`}
                  className={`${icon.bg} rounded-xl p-4 text-center hover:shadow-md transition-shadow`}
                >
                  <div className="text-2xl mb-1">{icon.emoji}</div>
                  <p className="text-xs font-medium text-gray-700">{cat.category}</p>
                </Link>
              );
            })}
          </div>

          {/* All Products */}
          <div className="mb-4">
            <h2 className="text-lg font-semibold text-gray-900">All products</h2>
          </div>
          <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-4 xl:grid-cols-5 gap-4">
            {products.map((p) => (
              <ProductCard key={p.id} product={p} onAddToCart={onAddToCart} />
            ))}
          </div>
        </>
      )}
    </div>
  );
}

FILEEOF
echo "Created src/pages/HomePage.jsx"

cat > src/pages/CategoryPage.jsx << 'FILEEOF'
import { useState, useEffect } from 'react';
import { useParams, Link } from 'react-router-dom';
import { getProducts } from '../api';
import ProductCard from '../components/ProductCard';

const CATEGORY_NAMES = {
  fruits: 'Fruits',
  vegetables: 'Vegetables',
  dairy: 'Dairy',
  meat: 'Meat & Seafood',
  bakery: 'Bakery',
  pantry: 'Pantry',
  beverages: 'Beverages',
};

export default function CategoryPage({ onAddToCart }) {
  const { categoryId } = useParams();
  const [products, setProducts] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    setLoading(true);
    getProducts({ category: categoryId })
      .then((res) => setProducts(res.data.products))
      .catch(console.error)
      .finally(() => setLoading(false));
  }, [categoryId]);

  const categoryName = CATEGORY_NAMES[categoryId] || categoryId;

  return (
    <div>
      <div className="flex items-center gap-2 text-sm text-gray-500 mb-4">
        <Link to="/" className="hover:text-green-600">Home</Link>
        <span>/</span>
        <span className="text-gray-900 font-medium">{categoryName}</span>
      </div>

      <h1 className="text-2xl font-bold text-gray-900 mb-6">{categoryName}</h1>

      {loading ? (
        <div className="flex items-center justify-center py-20">
          <div className="w-8 h-8 border-3 border-green-600 border-t-transparent rounded-full animate-spin" />
        </div>
      ) : products.length === 0 ? (
        <p className="text-gray-500 text-center py-12">No products in this category.</p>
      ) : (
        <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-4 xl:grid-cols-5 gap-4">
          {products.map((p) => (
            <ProductCard key={p.id} product={p} onAddToCart={onAddToCart} />
          ))}
        </div>
      )}
    </div>
  );
}

FILEEOF
echo "Created src/pages/CategoryPage.jsx"

cat > src/pages/OrdersPage.jsx << 'FILEEOF'
import { useState, useEffect } from 'react';
import { getUserOrders } from '../api';

export default function OrdersPage({ userId }) {
  const [orders, setOrders] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    getUserOrders(userId)
      .then((res) => setOrders(res.data.orders))
      .catch(console.error)
      .finally(() => setLoading(false));
  }, [userId]);

  if (loading) {
    return (
      <div className="flex items-center justify-center py-20">
        <div className="w-8 h-8 border-3 border-green-600 border-t-transparent rounded-full animate-spin" />
      </div>
    );
  }

  return (
    <div>
      <h1 className="text-2xl font-bold text-gray-900 mb-6">My Orders</h1>

      {orders.length === 0 ? (
        <div className="text-center py-12 text-gray-400">
          <p className="text-lg mb-2">No orders yet</p>
          <p className="text-sm">Start shopping to see your orders here</p>
        </div>
      ) : (
        <div className="space-y-4">
          {orders.map((order) => (
            <div key={order.id} className="bg-white border border-gray-200 rounded-xl p-5">
              <div className="flex items-center justify-between mb-3">
                <div>
                  <p className="text-xs text-gray-400 font-mono">#{order.id.slice(0, 8)}</p>
                  <p className="text-sm text-gray-500 mt-1">
                    {new Date(order.createdAt).toLocaleDateString('en-US', {
                      month: 'short', day: 'numeric', year: 'numeric', hour: '2-digit', minute: '2-digit'
                    })}
                  </p>
                </div>
                <div className="text-right">
                  <span className="inline-block px-3 py-1 text-xs font-medium rounded-full bg-green-50 text-green-700 capitalize">
                    {order.status}
                  </span>
                  <p className="text-lg font-semibold text-gray-900 mt-1">${order.totalAmount.toFixed(2)}</p>
                </div>
              </div>
              <div className="border-t pt-3 space-y-2">
                {order.items.map((item, idx) => (
                  <div key={idx} className="flex justify-between text-sm">
                    <span className="text-gray-600">
                      {item.name} <span className="text-gray-400">x{item.quantity}</span>
                    </span>
                    <span className="text-gray-900 font-medium">
                      ${(item.price * item.quantity).toFixed(2)}
                    </span>
                  </div>
                ))}
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}

FILEEOF
echo "Created src/pages/OrdersPage.jsx"

echo ""
echo "All frontend files created! Run: npm run dev"
