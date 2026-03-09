const API_URL = import.meta.env.VITE_API_URL || "http://localhost:5280";

class ApiService {
  private token: string | null = null;

  setToken(token: string | null) {
    this.token = token;
    if (token) {
      localStorage.setItem("token", token);
    } else {
      localStorage.removeItem("token");
    }
  }

  getToken(): string | null {
    if (!this.token) {
      this.token = localStorage.getItem("token");
    }
    return this.token;
  }

  private async request<T>(
    endpoint: string,
    options: RequestInit = {},
  ): Promise<T> {
    const headers: HeadersInit = {
      "Content-Type": "application/json",
      ...options.headers,
    };

    const token = this.getToken();
    if (token) {
      (headers as Record<string, string>)["Authorization"] = `Bearer ${token}`;
    }

    const response = await fetch(`${API_URL}${endpoint}`, {
      ...options,
      headers,
    });

    if (!response.ok) {
      const error = await response.text();
      throw new Error(error || `HTTP ${response.status}`);
    }

    return response.json();
  }

  // Auth
  async login(email: string, password: string) {
    return this.request<{ token: string; user: any; isAdmin: boolean }>("/api/auth/login", {
      method: "POST",
      body: JSON.stringify({ email, password }),
    });
  }

  async register(data: {
    name: string;
    email: string;
    password: string;
    phone: string;
    address: string;
    dateOfBirth: string;
    lockboxCode: string;
  }) {
    return this.request<{ token: string; user: any; isAdmin: boolean }>("/api/auth/register", {
      method: "POST",
      body: JSON.stringify(data),
    });
  }

  async registerAdmin(data: {
    name: string;
    email: string;
    password: string;
    adminSecret: string;
  }) {
    return this.request<{ token: string; user: any; isAdmin: boolean }>("/api/auth/register-admin", {
      method: "POST",
      body: JSON.stringify(data),
    });
  }

  // Users
  async getUsers() {
    return this.request<any[]>("/api/users");
  }

  async getUser(id: string) {
    return this.request<any>(`/api/users/${id}`);
  }

  async updateUser(id: string, data: {
    name?: string;
    phone?: string;
    address?: string;
    dateOfBirth?: string;
    lockboxCode?: string;
    emergencyContacts?: Array<{
      name: string;
      relationship: string;
      phone: string;
      email?: string;
    }>;
    medicalConditions?: string[];
    medications?: string[];
    notes?: string;
  }) {
    return this.request<any>(`/api/users/${id}`, {
      method: "PUT",
      body: JSON.stringify(data),
    });
  }

  // Devices
  async getDevices() {
    return this.request<any[]>("/api/devices");
  }

  async createDevice(data: { userId: string; type: string }) {
    return this.request<any>("/api/devices", {
      method: "POST",
      body: JSON.stringify(data),
    });
  }

  async updateDevice(
    id: string,
    data: { status?: string; batteryLevel?: number; signalStrength?: string },
  ) {
    return this.request<any>(`/api/devices/${id}`, {
      method: "PUT",
      body: JSON.stringify(data),
    });
  }

  // Alerts
  async getAlerts() {
    return this.request<any[]>("/api/alerts");
  }

  async acknowledgeAlert(id: string, acknowledgedBy: string) {
    return this.request<any>(`/api/alerts/${id}/acknowledge`, {
      method: "PUT",
      body: JSON.stringify({ acknowledgedBy }),
    });
  }

  // Logs
  async getLogs(limit = 100) {
    return this.request<any[]>(`/api/logs?limit=${limit}`);
  }

  async getStats() {
    return this.request<{
      totalDevices: number;
      onlineDevices: number;
      offlineDevices: number;
      lowBatteryDevices: number;
      activeAlerts: number;
      criticalAlerts: number;
    }>("/api/logs/stats");
  }
}

export const api = new ApiService();
