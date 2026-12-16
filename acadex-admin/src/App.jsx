import { useState, useEffect } from "react";
import {
  LayoutDashboard,
  GraduationCap,
  Building2,
  Users,
  BookOpen,
  ClipboardList,
  Settings,
  Search,
  Bell,
  ChevronDown,
  Menu,
  Plus,
  ArrowUpRight,
  Clock,
  CheckCircle2,
  University,
  LogOut,
} from "lucide-react";

import { onAuthStateChanged, signOut } from "firebase/auth";
import { doc, getDoc } from "firebase/firestore";

import { auth, db } from "./firebase";
import LoginPage from "./components/auth/LoginPage";
import "./App.css";

const navigation = [
  { label: "Overview", icon: LayoutDashboard },
  { label: "Universities", icon: GraduationCap },
  { label: "Faculties", icon: Building2 },
  { label: "Departments", icon: Users },
  { label: "Modules", icon: BookOpen },
  { label: "Submissions", icon: ClipboardList, count: 0 },
];

const stats = [
  { label: "Universities", value: "1", icon: GraduationCap },
  { label: "Faculties", value: "1", icon: Building2 },
  { label: "Departments", value: "1", icon: Users },
  { label: "Total Modules", value: "0", icon: BookOpen },
];

function App() {
  const [activePage, setActivePage] = useState("Overview");
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [user, setUser] = useState(null);
  const [authLoading, setAuthLoading] = useState(true);

  // Monitor Firebase authentication and verify admin access.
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

  // Authentication loading screen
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

  // Show login page if the user is not an authorized admin.
  if (!user) {
    return <LoginPage onLogin={() => {}} />;
  }

  // Existing dashboard
  return (
    <div className="app-container">
      <aside className={`sidebar ${sidebarOpen ? "sidebar-open" : ""}`}>
        <div className="brand">
          <div className="brand-icon">
            <GraduationCap size={25} />
          </div>
          <div>
            <h2>ACADEX</h2>
            <span>ADMIN PORTAL</span>
          </div>
        </div>

        <div className="nav-section">
          <p className="nav-heading">MAIN MENU</p>

          {navigation.map((item) => {
            const Icon = item.icon;

            return (
              <button
                key={item.label}
                className={`nav-item ${
                  activePage === item.label ? "active" : ""
                }`}
                onClick={() => {
                  setActivePage(item.label);
                  setSidebarOpen(false);
                }}
              >
                <Icon size={19} />
                <span>{item.label}</span>

                {item.count > 0 && (
                  <span className="nav-count">{item.count}</span>
                )}
              </button>
            );
          })}
        </div>

        <div className="sidebar-bottom">
          <button className="nav-item">
            <Settings size={19} />
            <span>Settings</span>
          </button>

          <button className="nav-item" onClick={handleLogout}>
            <LogOut size={19} />
            <span>Logout</span>
          </button>

          <div className="sidebar-profile">
            <div className="avatar">
              {user.email?.charAt(0).toUpperCase() || "A"}
            </div>
            <div>
              <strong>{user.email}</strong>
              <span>Administrator</span>
            </div>
          </div>
        </div>
      </aside>

      {sidebarOpen && (
        <div
          className="sidebar-overlay"
          onClick={() => setSidebarOpen(false)}
        />
      )}

      <main className="main-content">
        <header className="topbar">
          <button
            className="mobile-menu"
            onClick={() => setSidebarOpen(!sidebarOpen)}
          >
            <Menu size={22} />
          </button>

          <div className="breadcrumb">
            <span>Acadex</span>
            <span>/</span>
            <strong>{activePage}</strong>
          </div>

          <div className="topbar-actions">
            <button className="icon-button">
              <Search size={19} />
            </button>

            <button className="icon-button notification-button">
              <Bell size={19} />
              <span />
            </button>

            <div className="topbar-admin">
              <div className="avatar">
                {user.email?.charAt(0).toUpperCase() || "A"}
              </div>
              <ChevronDown size={16} />
            </div>
          </div>
        </header>

        <div className="page-content">
          <div className="welcome-section">
            <div>
              <p className="eyebrow">ACADEMIC MANAGEMENT</p>
              <h1>{activePage}</h1>
              <p className="welcome-description">
                Manage academic information and keep Acadex up to date.
              </p>
            </div>

            <button className="primary-button">
              <Plus size={18} />
              Add University
            </button>
          </div>

          <section className="stats-grid">
            {stats.map((stat) => {
              const Icon = stat.icon;

              return (
                <div className="stat-card" key={stat.label}>
                  <div className="stat-top">
                    <div className="stat-icon">
                      <Icon size={21} />
                    </div>
                    <ArrowUpRight size={17} className="stat-arrow" />
                  </div>

                  <h2>{stat.value}</h2>
                  <p>{stat.label}</p>
                </div>
              );
            })}
          </section>

          <section className="content-grid">
            <div className="panel university-panel">
              <div className="panel-header">
                <div>
                  <h2>Academic Structure</h2>
                  <p>Your registered academic institutions</p>
                </div>
                <button className="text-button">View all</button>
              </div>

              <div className="university-card">
                <div className="university-icon">
                  <University size={25} />
                </div>

                <div className="university-info">
                  <h3>University of Ruhuna</h3>
                  <p>UoR · Sri Lanka</p>
                </div>

                <span className="status-badge">Active</span>
              </div>

              <div className="structure-details">
                <div>
                  <span>Faculty</span>
                  <strong>Engineering</strong>
                </div>
                <div>
                  <span>Department</span>
                  <strong>Computer Engineering</strong>
                </div>
              </div>

              <button className="outline-button">
                <Plus size={16} />
                Manage Academic Structure
              </button>
            </div>

            <div className="panel submissions-panel">
              <div className="panel-header">
                <div>
                  <h2>Module Submissions</h2>
                  <p>Review student-added modules</p>
                </div>
                <ClipboardList size={21} className="panel-icon" />
              </div>

              <div className="empty-state">
                <div className="empty-icon">
                  <BookOpen size={26} />
                </div>
                <h3>No pending submissions</h3>
                <p>
                  New modules submitted by students will appear here for review.
                </p>
                <button className="text-button">
                  View submissions <ArrowUpRight size={15} />
                </button>
              </div>
            </div>
          </section>

          <section className="panel activity-panel">
            <div className="panel-header">
              <div>
                <h2>Quick Overview</h2>
                <p>Current academic database status</p>
              </div>
            </div>

            <div className="overview-row">
              <div className="overview-item">
                <CheckCircle2 size={20} />
                <div>
                  <strong>University registered</strong>
                  <span>University of Ruhuna</span>
                </div>
              </div>

              <span className="status-badge">Completed</span>
            </div>

            <div className="overview-row">
              <div className="overview-item">
                <Clock size={20} />
                <div>
                  <strong>Module database</strong>
                  <span>Ready for module registration</span>
                </div>
              </div>

              <span className="pending-badge">Not started</span>
            </div>
          </section>

          <footer className="footer">
            <span>© 2026 Acadex Admin</span>
            <span>Academic Management Portal</span>
          </footer>
        </div>
      </main>
    </div>
  );
}

export default App;
