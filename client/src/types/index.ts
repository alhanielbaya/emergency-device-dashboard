export interface User {
  id: string;
  name: string;
  email: string;
  phone: string;
  address: string;
  dateOfBirth: string;
  lockboxCode: string;
  emergencyContacts: EmergencyContact[];
  medicalConditions: string[];
  medications: string[];
  notes: string;
}

export interface EmergencyContact {
  id: string;
  name: string;
  relationship: string;
  phone: string;
  email?: string;
}

export interface Device {
  id: string;
  userId: string;
  userName: string;
  type: 'pendant' | 'wristband' | 'mobile';
  status: 'online' | 'offline';
  batteryLevel: number;
  lastHeartbeat: string;
  signalStrength: 'strong' | 'medium' | 'weak';
}

export interface Alert {
  id: string;
  deviceId: string;
  userId: string;
  userName: string;
  type: 'sos' | 'fall' | 'low_battery' | 'offline' | 'heartbeat_timeout';
  severity: 'critical' | 'warning' | 'info';
  message: string;
  timestamp: string;
  acknowledged: boolean;
  acknowledgedBy?: string;
  acknowledgedAt?: string;
}

export interface LogEntry {
  id: string;
  timestamp: string;
  level: 'info' | 'warning' | 'error' | 'critical';
  category: 'alert' | 'device' | 'user' | 'system' | 'acknowledge';
  message: string;
  userId?: string;
  deviceId?: string;
  details?: string;
}

export interface DashboardStats {
  totalDevices: number;
  onlineDevices: number;
  offlineDevices: number;
  lowBatteryDevices: number;
  activeAlerts: number;
  criticalAlerts: number;
}
