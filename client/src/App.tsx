import { useEffect, useState } from "react";
import { useDashboard } from "./context";
import Dashboard from "./pages/Dashboard";
import Login from "./app/Login";
import Register from "./app/Register";
import "./index.css";

function App() {
  const { isAuthenticated, loading } = useDashboard();
  const [currentRoute, setCurrentRoute] = useState(window.location.pathname);

  useEffect(() => {
    const handlePopState = () => {
      setCurrentRoute(window.location.pathname);
    };
    window.addEventListener("popstate", handlePopState);
    return () => window.removeEventListener("popstate", handlePopState);
  }, []);

  // If authenticated, show dashboard
  if (isAuthenticated) {
    if (loading) {
      return (
        <div className="min-h-screen flex items-center justify-center bg-gray-100">
          <div className="text-center">
            <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-indigo-600 mx-auto"></div>
            <p className="mt-4 text-gray-600">Loading...</p>
          </div>
        </div>
      );
    }
    return <Dashboard />;
  }

  // If not authenticated, show login or register based on route
  switch (currentRoute) {
    case "/register":
      return <Register />;
    case "/login":
    case "/":
    default:
      return <Login />;
  }
}

export default App;