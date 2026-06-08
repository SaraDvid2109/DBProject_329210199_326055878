import {
  createContext,
  useCallback,
  useContext,
  useMemo,
  useState,
  type ReactNode,
} from "react";
import { api, clearToken, setToken } from "../api/client";

interface AuthContextValue {
  username: string | null;
  isAuthenticated: boolean;
  login: (username: string, password: string) => Promise<void>;
  logout: () => void;
}

const AuthContext = createContext<AuthContextValue | null>(null);

export function AuthProvider({ children }: { children: ReactNode }) {
  const [username, setUsername] = useState<string | null>(
    () => localStorage.getItem("clothohub_user"),
  );

  const login = useCallback(async (user: string, password: string) => {
    const res = await api.login(user, password);
    setToken(res.access_token);
    localStorage.setItem("clothohub_user", res.username);
    setUsername(res.username);
  }, []);

  const logout = useCallback(() => {
    clearToken();
    setUsername(null);
  }, []);

  const value = useMemo(
    () => ({
      username,
      isAuthenticated: Boolean(username && localStorage.getItem("clothohub_token")),
      login,
      logout,
    }),
    [username, login, logout],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error("useAuth must be used within AuthProvider");
  return ctx;
}
