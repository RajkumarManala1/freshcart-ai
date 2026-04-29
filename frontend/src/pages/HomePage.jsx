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

