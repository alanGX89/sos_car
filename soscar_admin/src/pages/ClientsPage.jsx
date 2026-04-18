import { useEffect, useState } from 'react';
import { Search, Users } from 'lucide-react';
import api from '../lib/api';

export default function ClientsPage() {
  const [clients, setClients] = useState([]);
  const [search, setSearch]   = useState('');
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    api.get('/admin/clients')
      .then((r) => setClients(r.data))
      .catch(console.error)
      .finally(() => setLoading(false));
  }, []);

  const filtered = clients.filter((c) =>
    c.fullName.toLowerCase().includes(search.toLowerCase()) ||
    c.email.toLowerCase().includes(search.toLowerCase())
  );

  return (
    <div className="p-8">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-8">
        <div>
          <h1 className="font-display text-2xl font-bold text-charcoal">Clientes</h1>
          <p className="text-gray-500 text-sm mt-1">Usuarios registrados en SOS Car</p>
        </div>
        <div className="flex items-center gap-2 bg-green-surface border border-green-light/40 px-4 py-2 rounded-xl">
          <Users size={16} className="text-green-primary" />
          <span className="text-sm font-semibold text-green-primary">
            {clients.length} clientes
          </span>
        </div>
      </div>

      <div className="relative max-w-xs mb-6">
        <Search size={15} className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400" />
        <input
          type="text"
          placeholder="Buscar cliente…"
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          className="w-full pl-9 pr-4 py-2.5 border border-gray-200 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-green-primary/30 focus:border-green-primary bg-white"
        />
      </div>

      {loading ? (
        <div className="flex justify-center py-16">
          <div className="w-8 h-8 border-2 border-green-primary/30 border-t-green-primary rounded-full animate-spin" />
        </div>
      ) : (
        <div className="bg-white rounded-2xl border border-gray-100 shadow-sm overflow-hidden">
          <table className="w-full text-sm">
            <thead>
              <tr className="border-b border-gray-100 bg-gray-50">
                {['Cliente', 'Ciudad', 'Teléfono', 'Solicitudes', 'Estado', 'Registro'].map((h) => (
                  <th key={h}
                    className="text-left px-6 py-4 font-semibold text-gray-500 text-xs uppercase tracking-wider">
                    {h}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody>
              {filtered.length === 0 ? (
                <tr>
                  <td colSpan={6} className="text-center py-12 text-gray-400">
                    No se encontraron clientes
                  </td>
                </tr>
              ) : (
                filtered.map((c) => (
                  <tr key={c.id}
                    className="border-b border-gray-50 hover:bg-gray-50/50 transition-colors">
                    <td className="px-6 py-4">
                      <div className="flex items-center gap-3">
                        <div className="w-9 h-9 rounded-xl bg-blue-50 flex items-center justify-center flex-shrink-0">
                          <span className="text-base font-bold text-blue-600">
                            {c.fullName[0]?.toUpperCase()}
                          </span>
                        </div>
                        <div>
                          <p className="font-semibold text-charcoal">{c.fullName}</p>
                          <p className="text-gray-400 text-xs">{c.email}</p>
                        </div>
                      </div>
                    </td>
                    <td className="px-6 py-4 text-gray-600">{c.city || '—'}</td>
                    <td className="px-6 py-4 text-gray-600">{c.phone || '—'}</td>
                    <td className="px-6 py-4">
                      <span className="font-semibold text-charcoal">
                        {c._count?.requests ?? 0}
                      </span>
                    </td>
                    <td className="px-6 py-4">
                      <span className={`status-badge ${c.isActive ? 'status-approved' : 'status-rejected'}`}>
                        {c.isActive ? '● Activo' : '● Inactivo'}
                      </span>
                    </td>
                    <td className="px-6 py-4 text-gray-400 text-xs">
                      {new Date(c.createdAt).toLocaleDateString('es-BO')}
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}
