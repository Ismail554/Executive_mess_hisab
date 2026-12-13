import React from 'react';
import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom';
import { AdminLayout } from './components/AdminLayout';
import { AuthProvider, useAuth } from './context/AuthContext';
import { AuditLogsPage } from './pages/AuditLogsPage';
import { DashboardPage } from './pages/DashboardPage';
import { ExportsPage } from './pages/ExportsPage';
import { LoginPage } from './pages/LoginPage';
import { MembersRbacPage } from './pages/MembersRbacPage';
import { PoliciesPage } from './pages/PoliciesPage';
import { ProvisionAccountPage } from './pages/ProvisionAccountPage';
import { SettlementBillsPage } from './pages/SettlementBillsPage';

const ProtectedRoute: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const { user, loading } = useAuth();
  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center text-sm text-slate-500">
        Verifying Super Admin session...
      </div>
    );
  }
  if (!user) return <Navigate to="/login" replace />;
  return <>{children}</>;
};

export const App: React.FC = () => {
  return (
    <AuthProvider>
      <BrowserRouter>
        <Routes>
          <Route path="/login" element={<LoginPage />} />
          <Route
            path="/"
            element={
              <ProtectedRoute>
                <AdminLayout />
              </ProtectedRoute>
            }
          >
            <Route index element={<DashboardPage />} />
            <Route path="settlement" element={<SettlementBillsPage />} />
            <Route path="provision" element={<ProvisionAccountPage />} />
            <Route path="members" element={<MembersRbacPage />} />
            <Route path="policies" element={<PoliciesPage />} />
            <Route path="audit" element={<AuditLogsPage />} />
            <Route path="exports" element={<ExportsPage />} />
          </Route>
          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </BrowserRouter>
    </AuthProvider>
  );
};

export default App;
