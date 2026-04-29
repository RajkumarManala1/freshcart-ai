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

