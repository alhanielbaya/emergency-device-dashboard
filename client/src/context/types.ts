import { createContext } from 'react';
import type { User, Device, Alert, LogEntry, DashboardStats } from '../types';

export interface DashboardContextType {
  users: User[];
  devices: Device[];
  alerts: Alert[];
  logs: LogEntry[];
  stats: DashboardStats;
  selectedUser: User | null;
  currentUser: User | null;
  isAuthenticated: boolean;
  isAdmin: boolean;
  loading: boolean;
  selectUser: (user: User | null) => void;
  acknowledgeAlert: (alertId: string, acknowledgedBy: string) => void;
  login: (email: string, password: string) => Promise<boolean>;
  logout: () => void;
  updateUser: (userId: string, data: Partial<User>) => Promise<boolean>;
}

export const DashboardContext = createContext<DashboardContextType | undefined>(undefined);
