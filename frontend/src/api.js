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

