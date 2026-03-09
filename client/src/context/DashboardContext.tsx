import React, { useState, useEffect, useCallback } from "react";
import type { User, Device, Alert, LogEntry } from "../types";
import { DashboardContext, type DashboardContextType } from "./types";
import { api } from "../services/api";

export const DashboardProvider: React.FC<{ children: React.ReactNode }> = ({
  children,
}) => {
  const [users, setUsers] = useState<User[]>([]);
  const [devices, setDevices] = useState<Device[]>([]);
  const [alerts, setAlerts] = useState<Alert[]>([]);
  const [logs, setLogs] = useState<LogEntry[]>([]);
  const [selectedUser, setSelectedUser] = useState<User | null>(null);
  const [currentUser, setCurrentUser] = useState<User | null>(null);
  const [isAuthenticated, setIsAuthenticated] = useState(!!api.getToken());
  const [isAdmin, setIsAdmin] = useState<boolean>(false);
  const [loading, setLoading] = useState(true);

  const stats = {
    totalDevices: devices.length,
    onlineDevices: devices.filter((d) => d.status === "online").length,
    offlineDevices: devices.filter((d) => d.status === "offline").length,
    lowBatteryDevices: devices.filter((d) => d.batteryLevel < 15).length,
    activeAlerts: alerts.filter((a) => !a.acknowledged).length,
    criticalAlerts: alerts.filter(
      (a) => a.severity === "critical" && !a.acknowledged,
    ).length,
  };

  const fetchData = useCallback(async () => {
    if (!isAuthenticated) return;

    try {
      setLoading(true);
      const [devicesData, alertsData, logsData, usersData] = await Promise.all([
        api.getDevices(),
        api.getAlerts(),
        api.getLogs(),
        api.getUsers(),
      ]);
      setDevices(devicesData);
      setAlerts(alertsData);
      setLogs(logsData);
      setUsers(usersData);
    } catch (error) {
      console.error("Failed to fetch data:", error);
    } finally {
      setLoading(false);
    }
  }, [isAuthenticated]);

  useEffect(() => {
    fetchData();

    const interval = setInterval(fetchData, 30000);
    return () => clearInterval(interval);
  }, [fetchData]);

  const addLog = useCallback((entry: Omit<LogEntry, "id">) => {
    const newLog: LogEntry = {
      ...entry,
      id: `l${Date.now()}`,
    };
    setLogs((prev) => [newLog, ...prev]);
  }, []);

  const acknowledgeAlert = useCallback(
    async (alertId: string, acknowledgedBy: string) => {
      try {
        await api.acknowledgeAlert(alertId, acknowledgedBy);
        setAlerts((prev) =>
          prev.map((a) =>
            a.id === alertId
              ? {
                  ...a,
                  acknowledged: true,
                  acknowledgedBy,
                  acknowledgedAt: new Date().toISOString(),
                }
              : a,
          ),
        );

        addLog({
          timestamp: new Date().toISOString(),
          level: "info",
          category: "acknowledge",
          message: `Alert acknowledged by ${acknowledgedBy}`,
          userId: alerts.find((a) => a.id === alertId)?.userId,
          deviceId: alerts.find((a) => a.id === alertId)?.deviceId,
          details: `Alert type: ${alerts.find((a) => a.id === alertId)?.type}`,
        });
      } catch (error) {
        console.error("Failed to acknowledge alert:", error);
      }
    },
    [alerts, addLog],
  );

  const login = useCallback(
    async (email: string, password: string): Promise<boolean> => {
      try {
        const response = await api.login(email, password);
        api.setToken(response.token);
        setIsAdmin(response.isAdmin);
        setCurrentUser(response.user);
        localStorage.setItem("isAdmin", response.isAdmin ? "true" : "false");
        localStorage.setItem("currentUser", JSON.stringify(response.user));
        setIsAuthenticated(true);
        return true;
      } catch (error) {
        console.error("Login failed:", error);
        return false;
      }
    },
    [],
  );

  const updateUser = useCallback(
    async (userId: string, data: Partial<User>): Promise<boolean> => {
      try {
        const updatedUser = await api.updateUser(userId, data);
        setCurrentUser(updatedUser);
        setUsers((prev) =>
          prev.map((u) => (u.id === userId ? updatedUser : u))
        );
        setSelectedUser((prev) => (prev?.id === userId ? updatedUser : prev));
        localStorage.setItem("currentUser", JSON.stringify(updatedUser));
        return true;
      } catch (error) {
        console.error("Failed to update user:", error);
        return false;
      }
    },
    []
  );

  const logout = useCallback(() => {
    api.setToken(null);
    setIsAuthenticated(false);
    setIsAdmin(false);
    setCurrentUser(null);
    localStorage.removeItem("isAdmin");
    localStorage.removeItem("currentUser");
    setSelectedUser(null);
    setDevices([]);
    setAlerts([]);
    setLogs([]);
    setUsers([]);
  }, []);

  const selectUser = useCallback((user: User | null) => {
    setSelectedUser(user);
  }, []);

  useEffect(() => {
    const storedIsAdmin = localStorage.getItem("isAdmin");
    const storedCurrentUser = localStorage.getItem("currentUser");
    if (storedIsAdmin === "true") {
      setIsAdmin(true);
    }
    if (storedCurrentUser) {
      try {
        setCurrentUser(JSON.parse(storedCurrentUser));
      } catch (e) {
        console.error("Failed to parse stored current user:", e);
      }
    }
  }, []);

  const value: DashboardContextType = {
    users,
    devices,
    alerts,
    logs,
    stats,
    selectedUser,
    currentUser,
    isAuthenticated,
    isAdmin,
    loading,
    selectUser,
    acknowledgeAlert,
    login,
    logout,
    updateUser,
  };

  return (
    <DashboardContext.Provider value={value}>
      {children}
    </DashboardContext.Provider>
  );
};
