import { useEffect, useState } from 'react';
import { CheckCircle, XCircle, Clock, Search, Filter, Star, Phone } from 'lucide-react';
import api from '../lib/api';

const SPECIALTY_LABELS = {
  llantas: '🛞 Llantas', bateria: '🔋 Batería', motor: '⚙️ Motor',
  frenos: '🛑 Frenos', carroceria: '🚗 Carrocería', diagnostico: '🔍 Diagnóstico',
  remolque: '🚛 Remolque', combustible: '⛽ Combustible',
  electrico_automotriz: '⚡ Eléctrico',
};

const STATUS_CONFIG = {
  pending:  { label: 'Pendiente', cls: 'status-pending',  icon: <Clock size={11} />  },
  approved: { label: 'Aprobado',  cls: 'status-approved', icon: <CheckCircle size={11} /> },
  rejected: { label: 'Rechazado', cls: 'status-rejected', icon: <XCircle size={11} />    },
};

export default function MechanicsPage() {
  const [mechanics, setMechanics] = useState([]);
  const [filter, setFilter]       = useState('all');
  const [search, setSearch]       = useState('');
  const [loading, setLoading]     = useState(true);
  const [selected, setSelected]   = useState(null);
  const [actionLoading, setActionLoading] = useState(false);

  function load() {
    setLoading(true);
    const qs = filter !== 'all' ? `?status=${filter}` : '';
    api.get(`/admin/mechanics${qs}`)
      .then((r) => setMechanics(r.data))
      .catch(console.error)
      .finally(() => setLoading(false));
  }

  useEffect(() => { load(); }, [filter]);

  async function verify(id, action) {
    setActionLoading(true);
    try {
      await api.put(`/admin/mechanics/${id}/verify`, { action });
      setSelected(null);
      load();
    } catch (err) {
      alert(err.response?.data?.error || 'Error al verificar');
    } finally {
      setActionLoading(false);
    }
  }

  const filtered = mechanics.filter((m) =>
    m.fullName.toLowerCase().includes(search.toLowerCase()) ||
    m.email.toLowerCase().includes(search.toLowerCase())
  );

  return (
    <div className="p-8">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-8">
        <div>
          <h1 className="font-display text-2xl font-bold text-charcoal">Mecánicos</h1>
          <p className="text-gray-500 text-sm mt-1">
            Gestiona y verifica los mecánicos registrados
          </p>
        </div>
        <div className="flex items-center gap-3 text-sm">
          <span className="text-gray-500">Total: <strong className="text-charcoal">{mechanics.length}</strong></span>
        </div>
      </div>

      {/* Filtros y búsqueda */}
      <div className="flex flex-col sm:flex-row gap-3 mb-6">
        <div className="relative flex-1 max-w-xs">
          <Search size={15} className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400" />
          <input
            type="text"
            placeholder="Buscar por nombre o email…"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            className="w-full pl-9 pr-4 py-2.5 border border-gray-200 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-green-primary/30 focus:border-green-primary bg-white"
          />
        </div>
        <div className="flex items-center gap-2">
          <Filter size={15} className="text-gray-400" />
          {['all', 'pending', 'approved', 'rejected'].map((f) => (
            <button
              key={f}
              onClick={() => setFilter(f)}
              className={`px-3 py-2 rounded-lg text-xs font-semibold transition-all ${
                filter === f
                  ? 'bg-charcoal text-white'
                  : 'bg-white border border-gray-200 text-gray-600 hover:border-charcoal'
              }`}
            >
              {f === 'all' ? 'Todos' : STATUS_CONFIG[f]?.label}
            </button>
          ))}
        </div>
      </div>

      {/* Tabla */}
      {loading ? (
        <div className="flex justify-center py-16">
          <div className="w-8 h-8 border-2 border-green-primary/30 border-t-green-primary rounded-full animate-spin" />
        </div>
      ) : (
        <div className="bg-white rounded-2xl border border-gray-100 shadow-sm overflow-hidden">
          <table className="w-full text-sm">
            <thead>
              <tr className="border-b border-gray-100 bg-gray-50">
                <th className="text-left px-6 py-4 font-semibold text-gray-500 text-xs uppercase tracking-wider">
                  Mecánico
                </th>
                <th className="text-left px-4 py-4 font-semibold text-gray-500 text-xs uppercase tracking-wider hidden md:table-cell">
                  Especialidades
                </th>
                <th className="text-left px-4 py-4 font-semibold text-gray-500 text-xs uppercase tracking-wider hidden lg:table-cell">
                  Calificación
                </th>
                <th className="text-left px-4 py-4 font-semibold text-gray-500 text-xs uppercase tracking-wider">
                  Estado
                </th>
                <th className="text-right px-6 py-4 font-semibold text-gray-500 text-xs uppercase tracking-wider">
                  Acciones
                </th>
              </tr>
            </thead>
            <tbody>
              {filtered.length === 0 ? (
                <tr>
                  <td colSpan={5} className="text-center py-12 text-gray-400">
                    No se encontraron mecánicos
                  </td>
                </tr>
              ) : (
                filtered.map((m) => {
                  const sc = STATUS_CONFIG[m.verificationStatus] || STATUS_CONFIG.pending;
                  return (
                    <tr key={m.id}
                      className="border-b border-gray-50 hover:bg-gray-50/50 transition-colors">
                      {/* Mecánico */}
                      <td className="px-6 py-4">
                        <div className="flex items-center gap-3">
                          <div className="w-10 h-10 rounded-xl bg-dark-slate/10 flex items-center justify-center flex-shrink-0">
                            <span className="text-lg">🔧</span>
                          </div>
                          <div>
                            <p className="font-semibold text-charcoal">{m.fullName}</p>
                            <p className="text-gray-500 text-xs">{m.email}</p>
                            {m.city && (
                              <p className="text-gray-400 text-xs">📍 {m.city}</p>
                            )}
                          </div>
                        </div>
                      </td>
                      {/* Especialidades */}
                      <td className="px-4 py-4 hidden md:table-cell">
                        <div className="flex flex-wrap gap-1">
                          {m.specialties?.slice(0, 3).map((s) => (
                            <span key={s.specialtyId}
                              className="text-xs bg-green-surface text-green-primary px-2 py-0.5 rounded-full font-medium">
                              {SPECIALTY_LABELS[s.specialtyId] || s.specialtyId}
                            </span>
                          ))}
                          {m.specialties?.length > 3 && (
                            <span className="text-xs text-gray-400">
                              +{m.specialties.length - 3}
                            </span>
                          )}
                        </div>
                      </td>
                      {/* Rating */}
                      <td className="px-4 py-4 hidden lg:table-cell">
                        <div className="flex items-center gap-1.5">
                          <Star size={13} className="text-amber-400 fill-amber-400" />
                          <span className="font-semibold text-charcoal text-sm">
                            {m.rating > 0 ? m.rating.toFixed(1) : '—'}
                          </span>
                          <span className="text-gray-400 text-xs">
                            ({m.jobsCompleted} jobs)
                          </span>
                        </div>
                      </td>
                      {/* Estado */}
                      <td className="px-4 py-4">
                        <span className={`status-badge ${sc.cls}`}>
                          {sc.icon} {sc.label}
                        </span>
                      </td>
                      {/* Acciones */}
                      <td className="px-6 py-4 text-right">
                        <button
                          onClick={() => setSelected(m)}
                          className="text-xs font-semibold text-green-primary hover:text-green-dark border border-green-light hover:bg-green-surface px-3 py-1.5 rounded-lg transition-all"
                        >
                          Ver detalle
                        </button>
                      </td>
                    </tr>
                  );
                })
              )}
            </tbody>
          </table>
        </div>
      )}

      {/* Modal detalle */}
      {selected && (
        <div className="fixed inset-0 bg-black/50 z-50 flex items-center justify-center p-4"
          onClick={() => setSelected(null)}>
          <div className="bg-white rounded-2xl w-full max-w-lg shadow-2xl overflow-hidden"
            onClick={(e) => e.stopPropagation()}>
            {/* Header del modal */}
            <div className="bg-charcoal px-6 py-5 flex items-center gap-3">
              <div className="w-12 h-12 rounded-xl bg-green-primary/20 flex items-center justify-center">
                <span className="text-2xl">🔧</span>
              </div>
              <div>
                <h3 className="font-display font-bold text-white text-lg">
                  {selected.fullName}
                </h3>
                <p className="text-green-light/70 text-sm">{selected.email}</p>
              </div>
            </div>

            <div className="p-6">
              <div className="grid grid-cols-2 gap-3 mb-5">
                {[
                  { label: 'CI', value: selected.ciNumber },
                  { label: 'Ciudad', value: selected.city || '—' },
                  { label: 'Experiencia', value: selected.experienceYears ? `${selected.experienceYears} años` : '—' },
                  { label: 'Trabajos', value: selected.jobsCompleted },
                  { label: 'Teléfono', value: selected.phone || '—' },
                  { label: 'Licencia', value: selected.licenseNumber || '—' },
                ].map(({ label, value }) => (
                  <div key={label} className="bg-gray-50 rounded-xl px-4 py-3">
                    <p className="text-gray-400 text-xs mb-0.5">{label}</p>
                    <p className="font-semibold text-charcoal text-sm">{value}</p>
                  </div>
                ))}
              </div>

              {/* Especialidades */}
              {selected.specialties?.length > 0 && (
                <div className="mb-5">
                  <p className="text-gray-500 text-xs font-semibold uppercase tracking-wider mb-2">
                    Especialidades
                  </p>
                  <div className="flex flex-wrap gap-2">
                    {selected.specialties.map((s) => (
                      <span key={s.specialtyId}
                        className="text-xs bg-green-surface text-green-primary px-3 py-1 rounded-full font-medium border border-green-light/40">
                        {SPECIALTY_LABELS[s.specialtyId] || s.specialtyId}
                      </span>
                    ))}
                  </div>
                </div>
              )}

              {/* Botones de verificación */}
              {selected.verificationStatus === 'pending' && (
                <div className="flex gap-3">
                  <button
                    onClick={() => verify(selected.id, 'approve')}
                    disabled={actionLoading}
                    className="flex-1 flex items-center justify-center gap-2 bg-green-primary hover:bg-green-dark text-white font-semibold py-3 rounded-xl transition-all disabled:opacity-60 shadow-lg shadow-green-primary/30"
                  >
                    <CheckCircle size={16} />
                    {actionLoading ? 'Procesando…' : 'Aprobar'}
                  </button>
                  <button
                    onClick={() => verify(selected.id, 'reject')}
                    disabled={actionLoading}
                    className="flex-1 flex items-center justify-center gap-2 bg-red-500 hover:bg-red-600 text-white font-semibold py-3 rounded-xl transition-all disabled:opacity-60"
                  >
                    <XCircle size={16} />
                    Rechazar
                  </button>
                </div>
              )}

              {selected.verificationStatus !== 'pending' && (
                <div className={`text-center py-3 rounded-xl font-semibold text-sm ${
                  selected.verificationStatus === 'approved'
                    ? 'bg-green-surface text-green-primary'
                    : 'bg-red-50 text-red-600'
                }`}>
                  {selected.verificationStatus === 'approved' ? '✅ Mecánico aprobado' : '❌ Mecánico rechazado'}
                </div>
              )}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
