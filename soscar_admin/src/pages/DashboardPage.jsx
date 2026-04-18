import { useEffect, useState } from 'react';
import {
  Users, UserCheck, Clock, CheckCircle,
  Wrench, AlertTriangle, TrendingUp, Activity
} from 'lucide-react';
import api from '../lib/api';

function StatCard({ label, value, icon: Icon, color, bg, trend }) {
  return (
    <div className="card hover:shadow-md transition-shadow duration-200">
      <div className="flex items-start justify-between">
        <div>
          <p className="text-sm font-medium text-gray-500 mb-1">{label}</p>
          <p className="text-3xl font-display font-bold text-charcoal">
            {value ?? <span className="text-gray-300">—</span>}
          </p>
          {trend && (
            <p className="text-xs text-green-primary mt-1.5 flex items-center gap-1">
              <TrendingUp size={11} />
              {trend}
            </p>
          )}
        </div>
        <div className={`p-3 rounded-xl ${bg}`}>
          <Icon size={22} className={color} />
        </div>
      </div>
    </div>
  );
}

function StatusBar({ label, value, total, color }) {
  const pct = total > 0 ? (value / total) * 100 : 0;
  return (
    <div className="mb-4">
      <div className="flex justify-between text-sm mb-1.5">
        <span className="text-gray-600 font-medium">{label}</span>
        <span className="font-bold text-charcoal">{value}</span>
      </div>
      <div className="h-2 bg-gray-100 rounded-full overflow-hidden">
        <div
          className={`h-full rounded-full transition-all duration-700 ${color}`}
          style={{ width: `${pct}%` }}
        />
      </div>
    </div>
  );
}

export default function DashboardPage() {
  const [stats, setStats] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    api.get('/admin/stats')
      .then((r) => setStats(r.data))
      .catch(console.error)
      .finally(() => setLoading(false));
  }, []);

  if (loading) {
    return (
      <div className="flex items-center justify-center h-full">
        <div className="w-8 h-8 border-3 border-green-primary/30 border-t-green-primary rounded-full animate-spin" />
      </div>
    );
  }

  const totalMechanics = stats?.mechanics.total || 0;

  return (
    <div className="p-8">
      {/* Header */}
      <div className="mb-8">
        <h1 className="font-display text-2xl font-bold text-charcoal">Dashboard</h1>
        <p className="text-gray-500 text-sm mt-1">
          Vista general de la plataforma SOS Car
        </p>
      </div>

      {/* KPIs */}
      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-5 mb-8">
        <StatCard
          label="Total clientes"
          value={stats?.clients.total}
          icon={Users}
          color="text-blue-600"
          bg="bg-blue-50"
          trend="Crecimiento activo"
        />
        <StatCard
          label="Mecánicos aprobados"
          value={stats?.mechanics.approved}
          icon={UserCheck}
          color="text-green-primary"
          bg="bg-green-surface"
        />
        <StatCard
          label="Solicitudes activas"
          value={stats?.requests.active}
          icon={Activity}
          color="text-amber-600"
          bg="bg-amber-50"
        />
        <StatCard
          label="Servicios completados"
          value={stats?.requests.completed}
          icon={CheckCircle}
          color="text-charcoal"
          bg="bg-gray-100"
        />
      </div>

      {/* Segunda fila */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">

        {/* Estado de mecánicos */}
        <div className="card lg:col-span-1">
          <div className="flex items-center gap-3 mb-6">
            <div className="p-2 bg-green-surface rounded-xl">
              <Wrench size={18} className="text-green-primary" />
            </div>
            <h2 className="font-display font-bold text-charcoal text-lg">
              Estado de mecánicos
            </h2>
          </div>
          <StatusBar
            label="Aprobados"
            value={stats?.mechanics.approved || 0}
            total={totalMechanics}
            color="bg-green-primary"
          />
          <StatusBar
            label="Pendientes de revisión"
            value={stats?.mechanics.pending || 0}
            total={totalMechanics}
            color="bg-amber-400"
          />
          <StatusBar
            label="Rechazados"
            value={stats?.mechanics.rejected || 0}
            total={totalMechanics}
            color="bg-red-400"
          />
          {stats?.mechanics.pending > 0 && (
            <div className="mt-4 flex items-center gap-2 text-amber-700 text-sm bg-amber-50 rounded-xl px-4 py-3 border border-amber-100">
              <Clock size={14} />
              <span>
                <strong>{stats.mechanics.pending}</strong> mecánico(s) esperando aprobación
              </span>
            </div>
          )}
        </div>

        {/* Solicitudes */}
        <div className="card lg:col-span-1">
          <div className="flex items-center gap-3 mb-6">
            <div className="p-2 bg-gray-100 rounded-xl">
              <CheckCircle size={18} className="text-charcoal" />
            </div>
            <h2 className="font-display font-bold text-charcoal text-lg">
              Solicitudes
            </h2>
          </div>
          {[
            { label: 'Total solicitudes', value: stats?.requests.total || 0, dot: 'bg-gray-400' },
            { label: 'Completadas', value: stats?.requests.completed || 0, dot: 'bg-green-primary' },
            { label: 'Activas ahora', value: stats?.requests.active || 0, dot: 'bg-amber-400' },
            { label: 'Emergencias', value: stats?.requests.emergency || 0, dot: 'bg-red-500' },
          ].map(({ label, value, dot }) => (
            <div key={label} className="flex items-center gap-3 py-2.5 border-b border-gray-50 last:border-0">
              <div className={`w-2.5 h-2.5 rounded-full flex-shrink-0 ${dot}`} />
              <span className="text-gray-600 text-sm flex-1">{label}</span>
              <span className="font-bold text-charcoal">{value}</span>
            </div>
          ))}
        </div>

        {/* Emergencias recientes */}
        <div className="card lg:col-span-1">
          <div className="flex items-center gap-3 mb-6">
            <div className="p-2 bg-red-50 rounded-xl">
              <AlertTriangle size={18} className="text-red-600" />
            </div>
            <h2 className="font-display font-bold text-charcoal text-lg">
              Resumen de hoy
            </h2>
          </div>
          <div className="space-y-3">
            <div className="flex items-center justify-between p-3 bg-red-50 rounded-xl border border-red-100">
              <div className="flex items-center gap-2">
                <span className="text-lg">🆘</span>
                <span className="text-sm font-medium text-red-700">Emergencias</span>
              </div>
              <span className="font-bold text-red-700">
                {stats?.requests.emergency || 0}
              </span>
            </div>
            <div className="flex items-center justify-between p-3 bg-green-surface rounded-xl border border-green-light/30">
              <div className="flex items-center gap-2">
                <span className="text-lg">✅</span>
                <span className="text-sm font-medium text-green-primary">Completados</span>
              </div>
              <span className="font-bold text-green-primary">
                {stats?.requests.completed || 0}
              </span>
            </div>
            <div className="flex items-center justify-between p-3 bg-amber-50 rounded-xl border border-amber-100">
              <div className="flex items-center gap-2">
                <span className="text-lg">⏳</span>
                <span className="text-sm font-medium text-amber-700">En proceso</span>
              </div>
              <span className="font-bold text-amber-700">
                {stats?.requests.active || 0}
              </span>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
