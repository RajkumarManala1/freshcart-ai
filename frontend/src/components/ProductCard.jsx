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

