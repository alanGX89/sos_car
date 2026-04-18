import { useEffect, useRef, useState, useCallback } from 'react';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';
import { RefreshCw, Wrench, Car, AlertTriangle } from 'lucide-react';
import api from '../lib/api';

const SANTA_CRUZ_CENTER = [-17.7833, -63.1821];
const REFRESH_MS = 5000;

const STATUS_LABELS = {
  accepted:    'Aceptado',
  on_the_way:  'En camino 🚗',
  arrived:     'Llegó 📍',
  in_progress: 'En trabajo 🔧',
};

function makeIcon(bg, border, emoji, size = 36) {
  return L.divIcon({
    className: '',
    html: `<div style="
      width:${size}px;height:${size}px;border-radius:50%;
      background:${bg};border:2.5px solid ${border};
      box-shadow:0 2px 8px rgba(0,0,0,0.25);
      display:flex;align-items:center;justify-content:center;
      font-size:${size * 0.45}px;
    ">${emoji}</div>`,
    iconSize:   [size, size],
    iconAnchor: [size / 2, size / 2],
    popupAnchor:[0, -size / 2],
  });
}

const ICON_MECHANIC  = makeIcon('#1C1C1E', '#43A047', '🔧', 36);
const ICON_WORKING   = makeIcon('#2E7D32', '#1B5E20', '⚙️', 40);
const ICON_CLIENT    = makeIcon('#C62828', '#8B0000', '🚗', 34);
const ICON_EMERGENCY = makeIcon('#D32F2F', '#B71C1C', '🆘', 42);

export default function MapaPage() {
  const mapRef      = useRef(null);
  const mapInstance = useRef(null);
  const layersRef   = useRef({});
  const [liveData, setLiveData] = useState({ mechanics: [], activeJobs: [] });
  const [lastUpdate, setLastUpdate] = useState(null);
  const [autoRefresh, setAutoRefresh] = useState(true);

  // Inicializar mapa
  useEffect(() => {
    mapInstance.current = L.map(mapRef.current, {
      center: SANTA_CRUZ_CENTER,
      zoom: 13,
      zoomControl: true,
    });

    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '© <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>',
      maxZoom: 19,
    }).addTo(mapInstance.current);

    return () => {
      mapInstance.current?.remove();
      mapInstance.current = null;
    };
  }, []);

  // Actualizar marcadores
  const updateMarkers = useCallback((data) => {
    if (!mapInstance.current) return;
    const usedIds = new Set();

    // Mecánicos disponibles
    data.mechanics.forEach((m) => {
      const id = `mech_${m.id}`;
      usedIds.add(id);
      const pos = [m.latitude, m.longitude];
      const mins = m.locationUpdatedAt
        ? Math.round((Date.now() - new Date(m.locationUpdatedAt)) / 60000)
        : '?';
      const specs = m.specialties?.map((s) => s.specialtyId).join(', ') || '—';
      const popup = `
        <div style="font-family:Inter,sans-serif;min-width:180px">
          <div style="background:#1C1C1E;color:#fff;padding:8px 10px;border-radius:8px 8px 0 0;margin:-13px -13px 10px">
            <strong>🔧 ${m.fullName}</strong>
          </div>
          <div style="font-size:12px;color:#555;line-height:1.7">
            ⭐ ${m.rating?.toFixed(1) || '—'}<br/>
            🔩 ${specs}<br/>
            📍 Hace ${mins} min
          </div>
        </div>`;

      if (layersRef.current[id]) {
        layersRef.current[id].setLatLng(pos).setPopupContent(popup);
      } else {
        layersRef.current[id] = L.marker(pos, { icon: ICON_MECHANIC })
          .addTo(mapInstance.current).bindPopup(popup);
      }
    });

    // Trabajos activos
    data.activeJobs.forEach((job) => {
      const isEmergency = job.isEmergency;

      // Marcador mecánico en trabajo
      if (job.mechanic?.latitude && job.mechanic?.longitude) {
        const id = `job_mech_${job.id}`;
        usedIds.add(id);
        const pos = [job.mechanic.latitude, job.mechanic.longitude];
        const popup = `
          <div style="font-family:Inter,sans-serif;min-width:180px">
            <div style="background:#2E7D32;color:#fff;padding:8px 10px;border-radius:8px 8px 0 0;margin:-13px -13px 10px">
              <strong>${STATUS_LABELS[job.status] || job.status}</strong>
            </div>
            <div style="font-size:12px;color:#555;line-height:1.7">
              🔧 <strong>${job.mechanic.fullName}</strong><br/>
              🚗 Cliente: ${job.client?.fullName || '—'}<br/>
              ${job.vehicleBrand ? `🏎️ ${job.vehicleBrand} ${job.vehicleModel || ''}` : ''}
              ${job.agreedPrice ? `<br/>💵 Bs ${job.agreedPrice}` : ''}
              ${isEmergency ? '<br/>🆘 <strong style="color:#C62828">EMERGENCIA</strong>' : ''}
            </div>
          </div>`;

        if (layersRef.current[id]) {
          layersRef.current[id].setLatLng(pos).setPopupContent(popup);
        } else {
          layersRef.current[id] = L.marker(pos, { icon: ICON_WORKING })
            .addTo(mapInstance.current).bindPopup(popup);
        }
      }

      // Marcador cliente / vehículo varado
      const clientId = `job_client_${job.id}`;
      usedIds.add(clientId);
      if (!layersRef.current[clientId]) {
        const popup = `
          <div style="font-family:Inter,sans-serif;min-width:180px">
            <div style="background:${isEmergency ? '#C62828' : '#37474F'};color:#fff;padding:8px 10px;border-radius:8px 8px 0 0;margin:-13px -13px 10px">
              <strong>${isEmergency ? '🆘 Emergencia' : '🚗 Vehículo varado'}</strong>
            </div>
            <div style="font-size:12px;color:#555;line-height:1.7">
              👤 ${job.client?.fullName || '—'}<br/>
              📞 ${job.client?.phone || '—'}
              ${job.licensePlate ? `<br/>🔖 ${job.licensePlate}` : ''}
            </div>
          </div>`;
        layersRef.current[clientId] = L.marker(
          [job.latitude, job.longitude],
          { icon: isEmergency ? ICON_EMERGENCY : ICON_CLIENT }
        ).addTo(mapInstance.current).bindPopup(popup);
      }

      // Línea mecánico ↔ cliente
      const lineId = `line_${job.id}`;
      usedIds.add(lineId);
      if (job.mechanic?.latitude) {
        const latlngs = [
          [job.mechanic.latitude, job.mechanic.longitude],
          [job.latitude, job.longitude],
        ];
        const lineColor = isEmergency ? '#C62828' : '#2E7D32';
        if (layersRef.current[lineId]) {
          layersRef.current[lineId].setLatLngs(latlngs);
        } else {
          layersRef.current[lineId] = L.polyline(latlngs, {
            color: lineColor, weight: 2.5, opacity: 0.6, dashArray: '8, 6',
          }).addTo(mapInstance.current);
        }
      }
    });

    // Limpiar marcadores viejos
    Object.keys(layersRef.current).forEach((id) => {
      if (!usedIds.has(id)) {
        layersRef.current[id].remove();
        delete layersRef.current[id];
      }
    });
  }, []);

  const fetchLive = useCallback(() => {
    api.get('/tracking/live')
      .then((r) => {
        setLiveData(r.data);
        setLastUpdate(new Date());
        updateMarkers(r.data);
      })
      .catch(console.error);
  }, [updateMarkers]);

  useEffect(() => {
    fetchLive();
    if (!autoRefresh) return;
    const interval = setInterval(fetchLive, REFRESH_MS);
    return () => clearInterval(interval);
  }, [fetchLive, autoRefresh]);

  const emergencyJobs = liveData.activeJobs.filter((j) => j.isEmergency);

  return (
    <div className="flex flex-col h-full">
      {/* Header del mapa */}
      <div className="flex items-center justify-between px-6 py-3.5 bg-white border-b border-gray-100 flex-shrink-0 shadow-sm">
        <div>
          <h1 className="font-display text-lg font-bold text-charcoal">
            Mapa en tiempo real
          </h1>
          <p className="text-xs text-gray-400 mt-0.5">
            OpenStreetMap · refresca cada 5s
            {lastUpdate && ` · ${lastUpdate.toLocaleTimeString('es-BO')}`}
          </p>
        </div>

        <div className="flex items-center gap-3 flex-wrap justify-end">
          {/* Emergencias */}
          {emergencyJobs.length > 0 && (
            <div className="flex items-center gap-1.5 bg-red-50 text-red-700 border border-red-200 px-3 py-1.5 rounded-full text-xs font-bold animate-pulse">
              <AlertTriangle size={12} />
              {emergencyJobs.length} emergencia{emergencyJobs.length > 1 ? 's' : ''}
            </div>
          )}

          {/* Leyenda */}
          <div className="hidden lg:flex items-center gap-4 text-xs text-gray-500 bg-gray-50 px-4 py-2 rounded-xl border border-gray-100">
            {[
              { dot: 'bg-dark-slate border-green-medium', label: 'Disponible' },
              { dot: 'bg-green-primary border-green-dark', label: 'En trabajo' },
              { dot: 'bg-red-600 border-red-800', label: 'Emergencia' },
              { dot: 'bg-red-500 border-red-700', label: 'Vehículo' },
            ].map(({ dot, label }) => (
              <span key={label} className="flex items-center gap-1.5">
                <span className={`w-3 h-3 rounded-full border-2 inline-block ${dot}`} />
                {label}
              </span>
            ))}
          </div>

          {/* Contadores */}
          <div className="flex items-center gap-2">
            <span className="flex items-center gap-1.5 bg-dark-slate/10 text-dark-slate px-3 py-1.5 rounded-full text-xs font-semibold border border-dark-slate/10">
              <Wrench size={12} /> {liveData.mechanics.length} disponibles
            </span>
            <span className="flex items-center gap-1.5 bg-green-surface text-green-primary px-3 py-1.5 rounded-full text-xs font-semibold border border-green-light/40">
              <Car size={12} /> {liveData.activeJobs.length} trabajos
            </span>
          </div>

          {/* Botón auto-refresh */}
          <button
            onClick={() => setAutoRefresh(!autoRefresh)}
            className={`p-2 rounded-xl transition-colors text-sm ${
              autoRefresh
                ? 'bg-green-surface text-green-primary border border-green-light/40'
                : 'bg-gray-100 text-gray-400'
            }`}
            title={autoRefresh ? 'Pausar refresco automático' : 'Activar refresco automático'}
          >
            <RefreshCw size={15} className={autoRefresh ? 'animate-spin' : ''} />
          </button>
        </div>
      </div>

      {/* Mapa */}
      <div ref={mapRef} className="flex-1" />
    </div>
  );
}
