// API Configuration
// Uses environment variables with fallback to API Gateway

const config = {
  API_GATEWAY_URL: import.meta.env.VITE_API_GATEWAY_URL || 'http://localhost:8090',
  AUTH_SERVICE_URL: import.meta.env.VITE_AUTH_SERVICE_URL || 'http://localhost:8090',
  PRODUCT_SERVICE_URL: import.meta.env.VITE_PRODUCT_SERVICE_URL || 'http://localhost:8090',
  ORDER_SERVICE_URL: import.meta.env.VITE_ORDER_SERVICE_URL || 'http://localhost:8090',
  CART_SERVICE_URL: import.meta.env.VITE_CART_SERVICE_URL || 'http://localhost:8090',
  PAYMENT_SERVICE_URL: import.meta.env.VITE_PAYMENT_SERVICE_URL || 'http://localhost:8090',
  CATEGORY_SERVICE_URL: import.meta.env.VITE_CATEGORY_SERVICE_URL || 'http://localhost:8090',
  USER_SERVICE_URL: import.meta.env.VITE_USER_SERVICE_URL || 'http://localhost:8090',
};

// Export individual URLs
export const API_GATEWAY_URL = config.API_GATEWAY_URL;
export const AUTH_SERVICE_URL = config.AUTH_SERVICE_URL;
export const PRODUCT_SERVICE_URL = config.PRODUCT_SERVICE_URL;
export const ORDER_SERVICE_URL = config.ORDER_SERVICE_URL;
export const CART_SERVICE_URL = config.CART_SERVICE_URL;
export const PAYMENT_SERVICE_URL = config.PAYMENT_SERVICE_URL;
export const CATEGORY_SERVICE_URL = config.CATEGORY_SERVICE_URL;
export const USER_SERVICE_URL = config.USER_SERVICE_URL;

// Export default config object
export default config;

// Helper function to build full URL
export const buildUrl = (service, path) => {
  const baseUrl = config[`${service.toUpperCase()}_SERVICE_URL`];
  if (!baseUrl) {
    console.warn(`Service ${service} not configured, using API Gateway`);
    return `${config.API_GATEWAY_URL}${path}`;
  }
  return `${baseUrl}${path}`;
};

// Helper function to get auth headers
export const getAuthHeaders = () => {
  const token = localStorage.getItem('token');
  const username = localStorage.getItem('username');
  const password = localStorage.getItem('password');
  
  const headers = {
    'Content-Type': 'application/json',
  };
  
  // If JWT token exists, use it
  if (token) {
    headers['Authorization'] = `Bearer ${token}`;
  }
  // Otherwise fall back to Basic Auth
  else if (username && password) {
    headers['Authorization'] = 'Basic ' + btoa(`${username}:${password}`);
  }
  
  return headers;
};

// Helper function for API calls with auth
export const apiCall = async (url, options = {}) => {
  const defaultOptions = {
    headers: getAuthHeaders(),
    ...options,
  };
  
  // Merge headers if provided in options
  if (options.headers) {
    defaultOptions.headers = {
      ...defaultOptions.headers,
      ...options.headers,
    };
  }
  
  try {
    const response = await fetch(url, defaultOptions);
    return response;
  } catch (error) {
    console.error('API call failed:', error);
    throw error;
  }
};

// Fetch wrapper that always attaches auth headers for protected gateway routes
export const authFetch = async (url, options = {}) => {
  return apiCall(url, options);
};

// Log configuration in development
if (import.meta.env.DEV) {
  console.log('API Configuration:', config);
}
