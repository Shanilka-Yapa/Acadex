import { Search, Bell, ChevronDown, Menu } from "lucide-react";

export default function Header({
  activePage,
  sidebarOpen,
  setSidebarOpen,
  user,
}) {
  return (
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
            {user?.email?.charAt(0).toUpperCase() || "A"}
          </div>
          <ChevronDown size={16} />
        </div>
      </div>
    </header>
  );
}
