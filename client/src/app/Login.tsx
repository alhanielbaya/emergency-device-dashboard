import React, { useState } from "react";
import { useDashboard } from "../context";
import { api } from "../services/api";

const Login: React.FC = () => {
  const { login } = useDashboard();
  const [formData, setFormData] = useState({
    email: "",
    password: "",
  });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");
  const [showAdminRegister, setShowAdminRegister] = useState(false);
  const [adminData, setAdminData] = useState({
    name: "",
    email: "",
    password: "",
    adminSecret: "",
  });
  const [adminLoading, setAdminLoading] = useState(false);
  const [adminError, setAdminError] = useState("");
  const [adminSuccess, setAdminSuccess] = useState(false);

  const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    setFormData({
      ...formData,
      [e.target.name]: e.target.value,
    });
  };

  const handleAdminChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    setAdminData({
      ...adminData,
      [e.target.name]: e.target.value,
    });
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError("");

    try {
      const success = await login(formData.email, formData.password);
      if (success) {
        window.location.href = "/dashboard";
      } else {
        setError("Invalid email or password.");
      }
    } catch (err: any) {
      setError(err.message || "Login failed. Please try again.");
    } finally {
      setLoading(false);
    }
  };

  const handleAdminRegister = async (e: React.FormEvent) => {
    e.preventDefault();
    setAdminLoading(true);
    setAdminError("");

    try {
      await api.registerAdmin(adminData);
      setAdminSuccess(true);
      setTimeout(() => {
        setShowAdminRegister(false);
        setAdminSuccess(false);
        setAdminData({ name: "", email: "", password: "", adminSecret: "" });
      }, 2000);
    } catch (err: any) {
      setAdminError(err.message || "Admin registration failed.");
    } finally {
      setAdminLoading(false);
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center bg-gray-100">
      {/* Admin Register Button */}
      <button
        onClick={() => setShowAdminRegister(!showAdminRegister)}
        className="absolute top-4 right-4 px-4 py-2 bg-gray-800 text-white text-sm font-medium rounded-md hover:bg-gray-700 transition-colors"
      >
        Admin Register
      </button>

      {/* Admin Registration Modal */}
      {showAdminRegister && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
          <div className="bg-white rounded-lg p-6 max-w-md w-full mx-4">
            <div className="flex justify-between items-center mb-4">
              <h3 className="text-xl font-bold text-gray-900">Admin Registration</h3>
              <button
                onClick={() => setShowAdminRegister(false)}
                className="text-gray-400 hover:text-gray-600"
              >
                <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
                </svg>
              </button>
            </div>

            {adminSuccess ? (
              <div className="bg-green-50 border border-green-200 text-green-700 px-4 py-3 rounded">
                Admin registered successfully! Redirecting...
              </div>
            ) : (
              <form onSubmit={handleAdminRegister} className="space-y-4">
                {adminError && (
                  <div className="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded">
                    {adminError}
                  </div>
                )}
                <div>
                  <input
                    type="text"
                    name="name"
                    required
                    value={adminData.name}
                    onChange={handleAdminChange}
                    className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-indigo-500 focus:border-indigo-500"
                    placeholder="Admin Name"
                  />
                </div>
                <div>
                  <input
                    type="email"
                    name="email"
                    required
                    value={adminData.email}
                    onChange={handleAdminChange}
                    className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-indigo-500 focus:border-indigo-500"
                    placeholder="Email address"
                  />
                </div>
                <div>
                  <input
                    type="password"
                    name="password"
                    required
                    value={adminData.password}
                    onChange={handleAdminChange}
                    className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-indigo-500 focus:border-indigo-500"
                    placeholder="Password"
                  />
                </div>
                <div>
                  <input
                    type="password"
                    name="adminSecret"
                    required
                    value={adminData.adminSecret}
                    onChange={handleAdminChange}
                    className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-indigo-500 focus:border-indigo-500"
                    placeholder="Admin Secret Key"
                  />
                </div>
                <button
                  type="submit"
                  disabled={adminLoading}
                  className="w-full py-2 px-4 bg-indigo-600 hover:bg-indigo-700 text-white font-medium rounded-md disabled:opacity-50"
                >
                  {adminLoading ? "Registering..." : "Register Admin"}
                </button>
              </form>
            )}
          </div>
        </div>
      )}

      <div className="max-w-md w-full space-y-8 p-10 bg-white rounded-xl shadow-lg">
        <div className="text-center">
          <h2 className="mt-6 text-3xl font-extrabold text-gray-900">
            Sign in to your account
          </h2>
        </div>

        {error && (
          <div className="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded">
            {error}
          </div>
        )}

        <form className="mt-8 space-y-6" onSubmit={handleSubmit}>
          <div className="rounded-md shadow-sm -space-y-px">
            <div>
              <input
                type="email"
                name="email"
                required
                value={formData.email}
                onChange={handleChange}
                className="appearance-none rounded-none relative block w-full px-3 py-2 border border-gray-300 placeholder-gray-500 text-gray-900 rounded-t-md focus:outline-none focus:ring-indigo-500 focus:border-indigo-500 focus:z-10 sm:text-sm"
                placeholder="Email address"
              />
            </div>
            <div>
              <input
                type="password"
                name="password"
                required
                value={formData.password}
                onChange={handleChange}
                className="appearance-none rounded-none relative block w-full px-3 py-2 border border-gray-300 placeholder-gray-500 text-gray-900 rounded-b-md focus:outline-none focus:ring-indigo-500 focus:border-indigo-500 focus:z-10 sm:text-sm"
                placeholder="Password"
              />
            </div>
          </div>

          <div>
            <button
              type="submit"
              disabled={loading}
              className="group relative w-full flex justify-center py-2 px-4 border border-transparent text-sm font-medium rounded-md text-white bg-indigo-600 hover:bg-indigo-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500 disabled:opacity-50"
            >
              {loading ? "Signing in..." : "Sign in"}
            </button>
          </div>
        </form>

        <div className="mt-6 text-sm flex flex-col justify-center items-center">
          <span className="text-gray-600">Don't have an account?</span>
          <a
            href="/register"
            className="mt-2 font-medium text-indigo-600 hover:text-indigo-500"
          >
            Create one
          </a>
        </div>
      </div>
    </div>
  );
};

export default Login;