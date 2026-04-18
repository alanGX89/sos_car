import { useEffect, useState } from 'react';
import { Search, Filter, AlertTriangle } from 'lucide-react';
import api from '../lib/api';

const STATUS_CONFIG = {
  pending:     { label: 'Pendiente',   cls: 'status-pending',   emoji: '⏳' },
  accepted:    { label: 'Aceptado',    cls: 'status-active',    emoji: '✅' },
  on_the_way:  { label: 'En camino',   cls: 'status-active',    emoji: '🚗' },
  arrived:     { label: 'Llegó',       cls: 'status-active',    emoji: '📍' },
  in_progress: { label: 'En progreso', cls: 'status-active',    emoji: '🔧' },
  completed:   { label: 'Completado',  cls: 'status-completed', emoji: '🏁' },
  cancelled:   { label: 'Cancelado',   cls: 'status-rejected',  emoji: '❌' },
};

const PROBLEM_LABELS = {
  llanta: '🛞 Llanta pinchada', bateria: '🔋 Batería', motor: '⚙️ Motor',
  combustible: '⛽ Sin combustible', frenos: '🛑 Frenos', otro: '🔧 Otro',
};

export default function RequestsPage() {
  const [requests, setRequests] = useState([]);
  const [filter, setFilter]     = useState('all');
  const [search, setSearch]     = useState('');
  const [loading, setLoading]   = useState(true);

  useEffect(() => {
    setLoading(true);
    const qs = filter !== 'all' ? `?status=${filter}` : '';
    api.get(`/admin/requests${qs}`)
      .then((r) => setRequests(r.data))
      .catch(console.error)
      .finally(() => setLoading(false));
  }, [filter]);

  const filtered = requests.filter((r) => {
    const q = search.toLowerCase();
    return (
      r.client?.fullName?.toLowerCase().includes(q) ||
      r.mechanic?.fullName?.toLowerCase().includes(q) ||
      r.licensePlate?.toLowerCase().includes(q)
    );
  });

  return (
    <div className="p-8">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-8">
        <div>
          <h1 className="font-display text-2xl font-bold text-charcoal">Solicitudes</h1>
          <p className="text-gray-500 text-sm mt-1">
            Historial de todos los servicios de auxilio
          </p>
        </div>
        <span className="text-sm text-gray-500 font-medium">
          Total: <strong className="text-charcoal">{requests.length}</strong>
        </span>
      </div>

      {/* Filtros */}
      <div className="flex flex-col sm:flex-row gap-3 mb-6">
        <div className="relative flex-1 max-w-xs">
          <Search size={15} className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400" />
          <input
            type="text"
            placeholder="Buscar por cliente, mecánico o placa…"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            className="w-full pl-9 pr-4 py-2.5 border border-gray-200 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-green-primary/30 focus:border-green-primary bg-white"
          />
        </div>
        <div className="flex items-center gap-2 flex-wrap">
          <Filter size={14} className="text-gray-400" />
          {['all', 'pending', 'on_the_way', 'in_progress', 'completed', 'cancelled'].map((f) => (
            <button
              key={f}
              onClick={() => setFilter(f)}
              className={`px-3 py-2 rounded-lg text-xs font-semibold transition-all ${
                filter === f
                  ? 'bg-charcoal text-white'
                  : 'bg-white border border-gray-200 text-gray-600 hover:border-charcoal'
              }`}
            >
              {f === 'all' ? 'Todos' : (STATUS_CONFIG[f]?.label || f)}
            </button>
          ))}
        </div>
      </div>

      {loading ? (
        <div className="flex justify-center py-16">
          <div className="w-8 h-8 border-2 border-green-primary/30 border-t-green-primary rounded-full animate-spin" />
        </div>
      ) : (
        <div className="space-y-3">
          {filtered.length === 0 ? (
            <div className="text-center py-16 text-gray-400">
              No se encontraron solicitudes
            </div>
          ) : (
            filtered.map((req) => {
              const sc = STATUS_CONFIG[req.status] || STATUS_CONFIG.pending;
              return (
                <div key={req.id}
                  className="bg-white rounded-2xl border border-gray-100 shadow-sm hover:shadow-md transition-shadow duration-200 p-5">
                  <div className="flex flex-col sm:flex-row sm:items-start gap-4">
                    {/* Icono emergencia */}
                    <div className={`w-12 h-12 rounded-xl flex items-center justify-center flex-shrink-0 ${
                      req.isEmergency ? 'bg-red-50 border-2 border-red-200' : 'bg-gray-50'
                    }`}>
                      <span className="text-2xl">
                        {req.isEmergency ? '🆘' : (PROBLEM_LABELS[req.problemType]?.split(' ')[0] || '🔧')}
                      </span>
                    </div>

                    {/* Info principal */}
                    <div className="flex-1">
                      <div className="flex flex-wrap items-center gap-2 mb-2">
                        <span className={`status-badge ${sc.cls}`}>
                          {sc.emoji} {sc.label}
                        </span>
                        {req.isEmergency && (
                          <span className="status-badge status-emergency">
                            <AlertTriangle size={10} /> Emergencia
                          </span>
                        )}
                        {req.agreedPrice && (
                          <span className="text-xs font-bold text-green-primary bg-green-surface px-2.5 py-1 rounded-full border border-green-light/40">
                            Bs {req.agreedPrice}
                          </span>
                        )}
                      </div>

                      <div className="grid grid-cols-1 sm:grid-cols-2 gap-2 text-sm">
                        <div>
                          <span className="text-gray-400">Cliente: </span>
                          <span className="font-semibold text-charcoal">
                            {req.client?.fullName || '—'}
                          </span>
                        </div>
                        <div>
                          <span className="text-gray-400">Mecánico: </span>
                          <span className="font-semibold text-charcoal">
                            {req.mechanic?.fullName || 'Sin asignar'}
                          </span>
                        </div>
                        {req.vehicleType && (
                          <div>
                            <span className="text-gray-400">Vehículo: </span>
                            <span className="font-medium text-charcoal">
                              {req.vehicleBrand} {req.vehicleModel} · {req.vehicleType}
                              {req.licensePlate && ` · ${req.licensePlate}`}
                            </span>
                          </div>
                        )}
                        {req.problemType && (
                          <div>
                            <span className="text-gray-400">Problema: </span>
                            <span className="font-medium text-charcoal">
                              {PROBLEM_LABELS[req.problemType] || req.problemType}
                            </span>
                          </div>
                        )}
                      </div>
                    </div>

                    {/* Fecha */}
                    <div className="text-right flex-shrink-0">
                      <p className="text-xs text-gray-400">
                        {new Date(req.createdAt).toLocaleDateString('es-BO')}
                      </p>
                      <p className="text-xs text-gray-300">
                        {new Date(req.createdAt).toLocaleTimeString('es-BO',
                          { hour: '2-digit', minute: '2-digit' })}
                      </p>
                      {req.rating && (
                        <p className="text-xs font-semibold text-amber-500 mt-1">
                          ⭐ {req.rating}/5
                        </p>
                      )}
                    </div>
                  </div>
                </div>
              );
            })
          )}
        </div>
      )}
    </div>
  );
}
