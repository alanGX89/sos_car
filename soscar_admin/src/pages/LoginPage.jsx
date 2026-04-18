import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Car, Lock, Mail, Eye, EyeOff, AlertCircle } from 'lucide-react';
import api from '../lib/api';

export default function LoginPage() {
  const navigate = useNavigate();
  const [email, setEmail]     = useState('');
  const [password, setPassword] = useState('');
  const [showPass, setShowPass] = useState(false);
  const [loading, setLoading]   = useState(false);
  const [error, setError]       = useState('');

  async function handleSubmit(e) {
    e.preventDefault();
    setError('');
    setLoading(true);
    try {
      const { data } = await api.post('/auth/admin/login', { email, password });
      localStorage.setItem('admin_token', data.token);
      navigate('/dashboard');
    } catch (err) {
      setError(err.response?.data?.error || 'Credenciales incorrectas');
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="min-h-screen flex">
      {/* Panel izquierdo — decorativo */}
      <div className="hidden lg:flex w-1/2 bg-charcoal flex-col items-center justify-center p-12 relative overflow-hidden">
        {/* Círculos decorativos */}
        <div className="absolute top-0 right-0 w-80 h-80 bg-green-primary/10 rounded-full -translate-y-1/2 translate-x-1/2" />
        <div className="absolute bottom-0 left-0 w-60 h-60 bg-green-medium/10 rounded-full translate-y-1/2 -translate-x-1/2" />

        <div className="relative z-10 text-center">
          <div className="w-24 h-24 bg-green-primary/20 border-2 border-green-light/30 rounded-3xl flex items-center justify-center mx-auto mb-8">
            <Car size={48} className="text-green-light" />
          </div>
          <h1 className="font-display text-4xl font-extrabold text-white mb-4 tracking-wide">
            SOS Car
          </h1>
          <p className="text-green-light/80 text-lg mb-12">
            Plataforma de auxilio mecánico<br />en tiempo real
          </p>

          {/* Features */}
          {[
            { icon: '🗺️', text: 'Mapa en tiempo real de mecánicos' },
            { icon: '🔧', text: 'Verificación de mecánicos con CI' },
            { icon: '📊', text: 'Dashboard y estadísticas detalladas' },
          ].map((f) => (
            <div key={f.text}
              className="flex items-center gap-3 text-left mb-4 bg-white/5 rounded-xl px-4 py-3">
              <span className="text-xl">{f.icon}</span>
              <span className="text-white/70 text-sm">{f.text}</span>
            </div>
          ))}
        </div>
      </div>

      {/* Panel derecho — formulario */}
      <div className="flex-1 flex items-center justify-center p-8 bg-gray-50">
        <div className="w-full max-w-md">
          {/* Logo mobile */}
          <div className="lg:hidden flex items-center gap-3 mb-10">
            <div className="w-10 h-10 bg-green-primary rounded-xl flex items-center justify-center">
              <Car size={20} className="text-white" />
            </div>
            <h1 className="font-display text-2xl font-bold text-charcoal">SOS Car</h1>
          </div>

          <h2 className="font-display text-3xl font-bold text-charcoal mb-2">
            Bienvenido
          </h2>
          <p className="text-gray-500 mb-8">Inicia sesión en el panel de administración.</p>

          {error && (
            <div className="flex items-center gap-3 bg-red-50 border border-red-200 text-red-700 rounded-xl px-4 py-3 mb-6 text-sm">
              <AlertCircle size={16} className="flex-shrink-0" />
              {error}
            </div>
          )}

          <form onSubmit={handleSubmit} className="space-y-5">
            {/* Email */}
            <div>
              <label className="block text-sm font-semibold text-gray-700 mb-2">
                Correo electrónico
              </label>
              <div className="relative">
                <Mail size={16} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-gray-400" />
                <input
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="admin@soscar.bo"
                  required
                  className="w-full pl-10 pr-4 py-3 border border-gray-200 rounded-xl text-sm bg-white focus:outline-none focus:ring-2 focus:ring-green-primary/30 focus:border-green-primary transition-all"
                />
              </div>
            </div>

            {/* Contraseña */}
            <div>
              <label className="block text-sm font-semibold text-gray-700 mb-2">
                Contraseña
              </label>
              <div className="relative">
                <Lock size={16} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-gray-400" />
                <input
                  type={showPass ? 'text' : 'password'}
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="••••••••"
                  required
                  className="w-full pl-10 pr-12 py-3 border border-gray-200 rounded-xl text-sm bg-white focus:outline-none focus:ring-2 focus:ring-green-primary/30 focus:border-green-primary transition-all"
                />
                <button
                  type="button"
                  onClick={() => setShowPass(!showPass)}
                  className="absolute right-3.5 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600"
                >
                  {showPass ? <EyeOff size={16} /> : <Eye size={16} />}
                </button>
              </div>
            </div>

            <button
              type="submit"
              disabled={loading}
              className="w-full bg-green-primary hover:bg-green-dark text-white font-semibold py-3.5 rounded-xl transition-all duration-200 disabled:opacity-60 shadow-lg shadow-green-primary/30 hover:shadow-green-dark/40"
            >
              {loading ? (
                <span className="flex items-center justify-center gap-2">
                  <svg className="animate-spin h-4 w-4" viewBox="0 0 24 24" fill="none">
                    <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4" />
                    <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4z" />
                  </svg>
                  Ingresando…
                </span>
              ) : 'Ingresar al Panel'}
            </button>
          </form>

          <p className="text-center text-xs text-gray-400 mt-8">
            SOS Car Admin · v1.0.0
          </p>
        </div>
      </div>
    </div>
  );
}
