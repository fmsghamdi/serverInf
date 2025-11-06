import axios from 'axios';

const API_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:5000/api/v1';

const api = axios.create({
  baseURL: API_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Request interceptor for adding auth token
api.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => Promise.reject(error)
);

// Response interceptor for handling errors
api.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      // Handle unauthorized
      localStorage.removeItem('token');
      window.location.href = '/login';
    }
    return Promise.reject(error);
  }
);

// Server API
export const serversApi = {
  getAll: (params?: {
    page?: number;
    pageSize?: number;
    searchTerm?: string;
    status?: string;
    environment?: string;
  }) => api.get('/servers', { params }),
  
  getById: (id: string) => api.get(`/servers/${id}`),
  
  create: (data: any) => api.post('/servers', data),
  
  update: (id: string, data: any) => api.put(`/servers/${id}`, data),
  
  delete: (id: string) => api.delete(`/servers/${id}`),
};

// Owners API
export const ownersApi = {
  getAll: () => api.get('/owners'),
  getById: (id: string) => api.get(`/owners/${id}`),
  create: (data: any) => api.post('/owners', data),
  update: (id: string, data: any) => api.put(`/owners/${id}`, data),
  delete: (id: string) => api.delete(`/owners/${id}`),
};

// Locations API
export const locationsApi = {
  getAll: () => api.get('/locations'),
  getById: (id: string) => api.get(`/locations/${id}`),
  create: (data: any) => api.post('/locations', data),
  update: (id: string, data: any) => api.put(`/locations/${id}`, data),
  delete: (id: string) => api.delete(`/locations/${id}`),
};

// Dashboard API
export const dashboardApi = {
  getStats: () => api.get('/dashboard/stats'),
  getServersByStatus: () => api.get('/dashboard/servers-by-status'),
  getServersByEnvironment: () => api.get('/dashboard/servers-by-environment'),
  getServersWithoutOwner: () => api.get('/dashboard/servers-without-owner'),
  getServersWithoutEDR: () => api.get('/dashboard/servers-without-edr'),
};

export default api;
