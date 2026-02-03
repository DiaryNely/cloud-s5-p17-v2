import api from './api';

export interface LoginRequest {
  email: string;
  password: string;
}

export interface RegisterRequest {
  email: string;
  password: string;
  nom?: string;
  prenom?: string;
  numEtu?: string;
  role?: string;
}

export interface AuthResponse {
  token: string;
  uid: string;
  email: string;
  role: string;
}

export const authService = {
  async login(credentials: LoginRequest): Promise<AuthResponse> {
    const { data } = await api.post('/api/auth/login', credentials);
    if (data.token) {
      localStorage.setItem('auth_token', data.token);
      localStorage.setItem('user_email', data.email);
      localStorage.setItem('user_role', data.role);
      localStorage.setItem('user_uid', data.uid);
    }
    return data;
  },

  async register(request: RegisterRequest): Promise<AuthResponse> {
    const { data } = await api.post('/api/auth/register', request);
    if (data.token) {
      localStorage.setItem('auth_token', data.token);
      localStorage.setItem('user_email', data.email);
      localStorage.setItem('user_role', data.role);
      localStorage.setItem('user_uid', data.uid);
    }
    return data;
  },

  logout() {
    localStorage.removeItem('auth_token');
    localStorage.removeItem('user_email');
    localStorage.removeItem('user_role');
    localStorage.removeItem('user_uid');
  },

  isAuthenticated(): boolean {
    return !!localStorage.getItem('auth_token');
  },

  getUser() {
    return {
      email: localStorage.getItem('user_email'),
      role: localStorage.getItem('user_role'),
      uid: localStorage.getItem('user_uid'),
    };
  },
};
