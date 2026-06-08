import { FormEvent, useState } from "react";
import { useNavigate } from "react-router-dom";
import { ApiError } from "../api/client";
import { useAuth } from "../context/AuthContext";
import { GLASS_CARD } from "../constants/glass";

export default function Login() {
  const { login } = useAuth();
  const navigate = useNavigate();
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    setError("");
    setLoading(true);
    try {
      await login(username, password);
      navigate("/");
    } catch (err) {
      setError(err instanceof ApiError ? String(err.message) : "Login failed");
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="glass-canvas flex min-h-screen items-center justify-center p-4">
      <div className="pointer-events-none absolute inset-0 overflow-hidden" aria-hidden>
        <div className="absolute left-[-10%] top-[-10%] h-96 w-96 rounded-full bg-purple-500 opacity-70 mix-blend-multiply blur-[128px] filter" />
        <div className="absolute bottom-[-10%] right-[-10%] h-96 w-96 rounded-full bg-cyan-400 opacity-70 mix-blend-multiply blur-[128px] filter" />
        <div className="absolute right-[15%] top-[20%] h-80 w-80 rounded-full bg-pink-500 opacity-60 mix-blend-multiply blur-[128px] filter" />
        <div className="absolute bottom-[20%] left-[20%] h-72 w-72 rounded-full bg-blue-500 opacity-65 mix-blend-multiply blur-[128px] filter" />
      </div>

      <div className="relative z-10 w-full max-w-md">
        <div className={`overflow-hidden p-8 ${GLASS_CARD}`}>
          <div
            className="pointer-events-none absolute inset-x-0 top-0 h-32 bg-gradient-to-b from-cyan-400/20 via-purple-400/10 to-transparent"
            aria-hidden
          />

          <div className="relative mb-8 text-center">
            <div className="mx-auto mb-5 flex h-16 w-16 items-center justify-center rounded-3xl border border-white/50 bg-gradient-to-br from-purple-500/30 to-cyan-400/30 text-2xl font-bold text-slate-900 shadow-[0_8px_32px_0_rgba(0,0,0,0.1)] backdrop-blur-md">
              C
            </div>
            <h1 className="text-3xl font-bold tracking-tight text-slate-900">ClothoHub</h1>
            <p className="mt-2 text-sm font-medium text-slate-600">
              Inventory &amp; Procurement — Fashion Retail
            </p>
          </div>

          <form onSubmit={handleSubmit} className="relative space-y-5">
            <div>
              <label htmlFor="username" className="mb-2 block text-sm font-semibold text-slate-800">
                Username
              </label>
              <input
                id="username"
                type="text"
                className="input-field"
                value={username}
                onChange={(e) => setUsername(e.target.value)}
                autoComplete="username"
                required
              />
            </div>
            <div>
              <label htmlFor="password" className="mb-2 block text-sm font-semibold text-slate-800">
                Password
              </label>
              <input
                id="password"
                type="password"
                className="input-field"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                autoComplete="current-password"
                required
              />
            </div>

            {error && (
              <p className={`px-4 py-2.5 text-sm font-medium text-red-800 ${GLASS_CARD} bg-red-500/10`}>
                {error}
              </p>
            )}

            <button type="submit" className="btn-primary w-full" disabled={loading}>
              {loading ? "Signing in..." : "Sign In"}
            </button>
          </form>
        </div>

        <p className="mt-5 text-center text-xs font-medium text-slate-500">
          Default: admin / clothohub2025
        </p>
      </div>
    </div>
  );
}
