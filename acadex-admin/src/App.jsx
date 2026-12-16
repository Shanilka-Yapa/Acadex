import { useState, useEffect } from "react";
import { GraduationCap } from "lucide-react";
import { onAuthStateChanged, signOut } from "firebase/auth";
import { doc, getDoc } from "firebase/firestore";

import { auth, db } from "./firebase";
import LoginPage from "./components/auth/LoginPage";
import Sidebar from "./components/layout/Sidebar";
import Header from "./components/layout/Header";
import DashboardPage from "./components/dashboard/DashboardPage";
import UniversitiesPage from "./pages/UniversitiesPage";

import "./App.css";

function App() {
  const [activePage, setActivePage] = useState("Overview");
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [user, setUser] = useState(null);
  const [authLoading, setAuthLoading] = useState(true);

  useEffect(() => {
    const unsubscribe = onAuthStateChanged(auth, async (currentUser) => {
      if (!currentUser) {
        setUser(null);
        setAuthLoading(false);
        return;
      }

      try {
        const adminRef = doc(db, "admins", currentUser.uid);
        const adminSnapshot = await getDoc(adminRef);

        if (adminSnapshot.exists() && adminSnapshot.data().active === true) {
          setUser(currentUser);
        } else {
          await signOut(auth);
          setUser(null);
        }
      } catch (error) {
        console.error("Admin verification failed:", error);
        await signOut(auth);
        setUser(null);
      } finally {
        setAuthLoading(false);
      }
    });

    return () => unsubscribe();
  }, []);

  const handleLogout = async () => {
    try {
      await signOut(auth);
      setUser(null);
    } catch (error) {
      console.error("Logout failed:", error);
    }
  };

  if (authLoading) {
    return (
      <div className="flex min-h-screen items-center justify-center bg-[#F5F7FB]">
        <div className="text-center">
          <GraduationCap size={38} className="mx-auto mb-3 text-[#001744]" />
          <p className="text-sm font-medium text-slate-500">
            Loading Acadex...
          </p>
        </div>
      </div>
    );
  }

  if (!user) {
    return <LoginPage onLogin={() => {}} />;
  }

  return (
    <div className="app-container">
      <Sidebar
        activePage={activePage}
        setActivePage={setActivePage}
        sidebarOpen={sidebarOpen}
        setSidebarOpen={setSidebarOpen}
        user={user}
        onLogout={handleLogout}
      />

      <main className="main-content">
        <Header
          activePage={activePage}
          sidebarOpen={sidebarOpen}
          setSidebarOpen={setSidebarOpen}
          user={user}
        />

        {activePage === "Overview" && <DashboardPage activePage={activePage} />}

        {activePage === "Universities" && <UniversitiesPage />}
      </main>
    </div>
  );
}

export default App;
