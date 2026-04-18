import { Outlet, NavLink, useNavigate } from 'react-router-dom';
import {
  LayoutDashboard, Users, Wrench, ClipboardList,
  Map, LogOut, Car
} from 'lucide-react';

const NAV = [
  { to: '/dashboard', icon: LayoutDashboard, label: 'Dashboard' },
  { to: '/mechanics',  icon: Wrench,          label: 'Mecánicos'  },
  { to: '/clients',    icon: Users,           label: 'Clientes'   },
  { to: '/requests',   icon: ClipboardList,   label: 'Solicitudes'},
  { to: '/mapa',       icon: Map,             label: 'Mapa Live'  },
];

export default function Layout() {
  const navigate = useNavigate();

  function logout() {
    localStorage.removeItem('admin_token');
    navigate('/login');
  }

  return (
    <div className="flex h-screen bg-gray-50 overflow-hidden">
      {/* ── Sidebar ────────────────────────────────────────────────────────── */}
      <aside className="w-64 flex flex-col bg-charcoal shadow-2xl flex-shrink-0">
        {/* Logo */}
        <div className="flex items-center gap-3 px-6 py-5 border-b border-white/10">
          <div className="w-10 h-10 rounded-xl bg-green-primary/20 border border-green-light/30 flex items-center justify-center">
            <Car size={20} className="text-green-light" />
          </div>
          <div>
            <p className="font-display font-bold text-white text-lg leading-none">SOS Car</p>
            <p className="text-xs text-green-light/70 mt-0.5">Panel Admin</p>
          </div>
        </div>

        {/* Navegación */}
        <nav className="flex-1 px-3 py-4 space-y-1">
          {NAV.map(({ to, icon: Icon, label }) => (
            <NavLink
              key={to}
              to={to}
              className={({ isActive }) =>
                `flex items-center gap-3 px-4 py-3 rounded-xl text-sm font-medium transition-all duration-150 ${
                  isActive
                    ? 'bg-green-primary text-white shadow-lg shadow-green-primary/30'
                    : 'text-white/60 hover:text-white hover:bg-white/8'
                }`
              }
            >
              <Icon size={18} />
              {label}
            </NavLink>
          ))}
        </nav>

        {/* Cerrar sesión */}
        <div className="px-3 py-4 border-t border-white/10">
          <button
            onClick={logout}
            className="w-full flex items-center gap-3 px-4 py-3 rounded-xl text-sm font-medium text-white/50 hover:text-red-400 hover:bg-red-500/10 transition-all duration-150"
          >
            <LogOut size={18} />
            Cerrar sesión
          </button>
        </div>
      </aside>

      {/* ── Contenido principal ─────────────────────────────────────────────── */}
      <main className="flex-1 overflow-auto">
        <Outlet />
      </main>
    </div>
  );
}
