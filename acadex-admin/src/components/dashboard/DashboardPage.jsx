import {
  GraduationCap,
  Building2,
  Users,
  BookOpen,
  ClipboardList,
  Plus,
  ArrowUpRight,
  Clock,
  CheckCircle2,
  University,
} from "lucide-react";

const stats = [
  { label: "Universities", value: "1", icon: GraduationCap },
  { label: "Faculties", value: "1", icon: Building2 },
  { label: "Departments", value: "1", icon: Users },
  { label: "Total Modules", value: "0", icon: BookOpen },
];

export default function DashboardPage({ activePage }) {
  return (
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
  );
}
