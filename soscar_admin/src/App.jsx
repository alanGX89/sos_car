import { Routes, Route, Navigate } from 'react-router-dom';
import Layout from './components/Layout';
import LoginPage from './pages/LoginPage';
import DashboardPage from './pages/DashboardPage';
import MechanicsPage from './pages/MechanicsPage';
import ClientsPage from './pages/ClientsPage';
import RequestsPage from './pages/RequestsPage';
import MapaPage from './pages/MapaPage';

function ProtectedRoute({ children }) {
  const token = localStorage.getItem('admin_token');
  return token ? children : <Navigate to="/login" replace />;
}

export default function App() {
  return (
    <Routes>
      <Route path="/login" element={<LoginPage />} />
      <Route
        path="/"
        element={
          <ProtectedRoute>
            <Layout />
          </ProtectedRoute>
        }
      >
        <Route index element={<Navigate to="/dashboard" replace />} />
        <Route path="dashboard"  element={<DashboardPage />} />
        <Route path="mechanics"  element={<MechanicsPage />} />
        <Route path="clients"    element={<ClientsPage />} />
        <Route path="requests"   element={<RequestsPage />} />
        <Route path="mapa"       element={<MapaPage />} />
      </Route>
    </Routes>
  );
}
