import { useState } from "react";
import { signInWithEmailAndPassword, signOut } from "firebase/auth";
import { doc, getDoc } from "firebase/firestore";
import { GraduationCap, Mail, Lock, Eye, EyeOff } from "lucide-react";
import { auth, db } from "../../firebase";

export default function LoginPage({ onLogin }) {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  const handleLogin = async (e) => {
    e.preventDefault();
    setError("");
    setLoading(true);

    try {
      const credentials = await signInWithEmailAndPassword(
        auth,
        email.trim(),
        password,
      );

      const adminRef = doc(db, "admins", credentials.user.uid);
      const adminSnapshot = await getDoc(adminRef);

      if (!adminSnapshot.exists() || adminSnapshot.data().active !== true) {
        await signOut(auth);
        setError("You are not authorized to access this dashboard.");
        return;
      }

      onLogin(credentials.user);
    } catch (err) {
      console.error("Login error:", err);

      if (
        err.code === "auth/invalid-credential" ||
        err.code === "auth/user-not-found" ||
        err.code === "auth/wrong-password"
      ) {
        setError("Incorrect email or password.");
      } else if (err.code === "auth/too-many-requests") {
        setError("Too many attempts. Please try again later.");
      } else {
        setError("Something went wrong. Please try again.");
      }
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center bg-[#F5F7FB] px-4 py-10">
      <div className="w-full max-w-md rounded-2xl border border-slate-200 bg-white p-8 shadow-xl shadow-[#001744]/5 sm:p-10">
        {/* Logo and branding */}
        <div className="mb-8">
          <div className="mb-5 flex h-14 w-14 items-center justify-center rounded-xl bg-[#001744] text-white">
            <GraduationCap size={32} strokeWidth={1.8} />
          </div>

          <h1 className="text-3xl font-bold tracking-tight text-[#001744]">
            Acadex
          </h1>

          <p className="mt-1 text-sm font-medium text-slate-500">
            Administration Portal
          </p>
        </div>

        {/* Heading */}
        <div className="mb-7">
          <h2 className="text-2xl font-semibold text-slate-900">
            Welcome back
          </h2>

          <p className="mt-2 text-sm text-slate-500">
            Sign in to manage your academic platform.
          </p>
        </div>

        {/* Login form */}
        <form onSubmit={handleLogin} className="space-y-5">
          <div>
            <label
              htmlFor="email"
              className="mb-2 block text-sm font-medium text-slate-700"
            >
              Email address
            </label>

            <div className="flex items-center rounded-lg border border-slate-300 px-3 transition focus-within:border-[#5B7FA3] focus-within:ring-2 focus-within:ring-[#C2DEFE]">
              <Mail size={18} className="shrink-0 text-slate-400" />

              <input
                id="email"
                type="email"
                placeholder="admin@example.com"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
                autoComplete="username"
                className="h-12 w-full bg-transparent px-3 text-sm text-slate-800 outline-none placeholder:text-slate-400"
              />
            </div>
          </div>

          <div>
            <label
              htmlFor="password"
              className="mb-2 block text-sm font-medium text-slate-700"
            >
              Password
            </label>

            <div className="flex items-center rounded-lg border border-slate-300 px-3 transition focus-within:border-[#5B7FA3] focus-within:ring-2 focus-within:ring-[#C2DEFE]">
              <Lock size={18} className="shrink-0 text-slate-400" />

              <input
                id="password"
                type={showPassword ? "text" : "password"}
                placeholder="Enter your password"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                required
                autoComplete="current-password"
                className="h-12 w-full bg-transparent px-3 text-sm text-slate-800 outline-none placeholder:text-slate-400"
              />

              <button
                type="button"
                onClick={() => setShowPassword(!showPassword)}
                className="text-slate-400 transition hover:text-slate-700"
                aria-label={showPassword ? "Hide password" : "Show password"}
              >
                {showPassword ? <EyeOff size={18} /> : <Eye size={18} />}
              </button>
            </div>
          </div>

          {error && (
            <div className="rounded-lg border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-600">
              {error}
            </div>
          )}

          <button
            type="submit"
            disabled={loading}
            className="w-full rounded-lg bg-[#001744] py-3 text-sm font-semibold text-white transition hover:bg-[#0B2B60] disabled:cursor-not-allowed disabled:opacity-60"
          >
            {loading ? "Signing in..." : "Sign in"}
          </button>
        </form>

        {/* Footer */}
        <div className="mt-8 border-t border-slate-100 pt-5 text-center">
          <p className="text-xs text-slate-400">
            Authorized administrators only
          </p>
        </div>
      </div>
    </div>
  );
}
