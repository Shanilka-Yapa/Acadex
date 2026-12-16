import {
  LayoutDashboard,
  GraduationCap,
  Building2,
  Users,
  BookOpen,
  ClipboardList,
  Settings,
  LogOut,
} from "lucide-react";

const navigation = [
  { label: "Overview", icon: LayoutDashboard },
  { label: "Universities", icon: GraduationCap },
  { label: "Faculties", icon: Building2 },
  { label: "Departments", icon: Users },
  { label: "Modules", icon: BookOpen },
  { label: "Submissions", icon: ClipboardList, count: 0 },
];

export default function Sidebar({
  activePage,
  setActivePage,
  sidebarOpen,
  setSidebarOpen,
  user,
  onLogout,
}) {
  return (
    <>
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

          <button className="nav-item" onClick={onLogout}>
            <LogOut size={19} />
            <span>Logout</span>
          </button>

          <div className="sidebar-profile">
            <div className="avatar">
              {user?.email?.charAt(0).toUpperCase() || "A"}
            </div>
            <div>
              <strong>{user?.email}</strong>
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
    </>
  );
}
