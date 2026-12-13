// @vitest-environment jsdom
import React from 'react';
import { MemoryRouter, Navigate, Route, Routes } from 'react-router-dom';
import { cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react';
import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest';
import { AdminLayout } from '../components/AdminLayout';
import { AuthProvider, useAuth } from '../context/AuthContext';
import { auth } from '../lib/firebase';
import { AuditLogsPage } from '../pages/AuditLogsPage';
import { DashboardPage } from '../pages/DashboardPage';
import { ExportsPage } from '../pages/ExportsPage';
import { LoginPage } from '../pages/LoginPage';
import { MembersRbacPage } from '../pages/MembersRbacPage';
import { PoliciesPage } from '../pages/PoliciesPage';
import { ProvisionAccountPage } from '../pages/ProvisionAccountPage';

const TestProtectedRoute: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const { user, loading } = useAuth();
  if (loading) {
    return <div>Verifying Super Admin session...</div>;
  }
  if (!user) return <Navigate to="/login" replace />;
  return <>{children}</>;
};

const TestAdminApp: React.FC<{ initialEntries?: string[] }> = ({ initialEntries = ['/'] }) => (
  <AuthProvider>
    <MemoryRouter initialEntries={initialEntries}>
      <Routes>
        <Route path="/login" element={<LoginPage />} />
        <Route
          path="/"
          element={
            <TestProtectedRoute>
              <AdminLayout />
            </TestProtectedRoute>
          }
        >
          <Route index element={<DashboardPage />} />
          <Route path="provision" element={<ProvisionAccountPage />} />
          <Route path="members" element={<MembersRbacPage />} />
          <Route path="policies" element={<PoliciesPage />} />
          <Route path="audit" element={<AuditLogsPage />} />
          <Route path="exports" element={<ExportsPage />} />
        </Route>
        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </MemoryRouter>
  </AuthProvider>
);

describe('Admin Web App live Firebase Emulator E2E', () => {
  beforeAll(async () => {
    await auth.signOut();
  });

  afterEach(() => {
    cleanup();
  });

  afterAll(async () => {
    await auth.signOut();
  });

  it('signs in via LoginPage UI using Quick-Fill and navigates to DashboardPage', async () => {
    render(<TestAdminApp initialEntries={['/login']} />);

    const quickFillBtn = await screen.findByRole('button', {
      name: /Quick-Fill Seeded Emulator Super Admin/i,
    });
    fireEvent.click(quickFillBtn);

    const emailInput = screen.getByPlaceholderText('superadmin@mess.local') as HTMLInputElement;
    const passwordInput = screen.getByPlaceholderText('••••••••') as HTMLInputElement;
    expect(emailInput.value).toBe('superadmin@mess.local');
    expect(passwordInput.value).toBe('superadmin123');

    fireEvent.click(screen.getByRole('button', { name: /Sign in to Admin Console/i }));

    expect(await screen.findByText('SUPER ADMIN VERIFIED', {}, { timeout: 15000 })).toBeTruthy();
    expect(await screen.findByText('Net Cash Collection (D)', {}, { timeout: 15000 })).toBeTruthy();
  }, 20000);

  it('renders DashboardPage with live seeded executive_mess_1 metrics', async () => {
    render(<TestAdminApp initialEntries={['/']} />);

    expect(await screen.findByText('Net Cash Collection (D)', {}, { timeout: 15000 })).toBeTruthy();
    expect(screen.getByText('Approved Bazar Expense (C)')).toBeTruthy();
    expect(screen.getByText('Collection Gap (D - C)')).toBeTruthy();
    expect(screen.getByText('Cash Discrepancy')).toBeTruthy();
    expect(screen.getByText('Financial & Integrity Alerts')).toBeTruthy();
    expect(screen.queryByText(/Failed to load mess governance metrics/i)).toBeNull();
  }, 20000);

  it('provisions a new member account via ProvisionAccountPage', async () => {
    render(<TestAdminApp initialEntries={['/provision']} />);

    expect(
      await screen.findByText('Super Admin Account Provisioning', {}, { timeout: 15000 }),
    ).toBeTruthy();

    fireEvent.change(screen.getByPlaceholderText('e.g. Mahmudul Hasan'), {
      target: { value: 'UI Tested Member' },
    });
    fireEvent.change(screen.getByPlaceholderText('member@mess.local'), {
      target: { value: 'ui_member@mess.local' },
    });
    fireEvent.change(screen.getByDisplayValue('password123'), {
      target: { value: 'password123' },
    });
    fireEvent.change(screen.getByPlaceholderText('01711000000'), {
      target: { value: '01799887766' },
    });

    fireEvent.click(screen.getByRole('button', { name: /Create Account & Membership/i }));

    const successBanner = await screen.findByText(
      /Account provisioned: ui_member@mess\.local \(UID: [^)]+\) in mess executive_mess_1/i,
      {},
      { timeout: 15000 },
    );
    expect(successBanner).toBeTruthy();
    expect(successBanner.className).toContain('bg-emerald-50');
  }, 20000);

  it('updates RBAC permissions for UI Tested Member via MembersRbacPage modal', async () => {
    render(<TestAdminApp initialEntries={['/members']} />);

    const memberNameEl = await screen.findByText('UI Tested Member', {}, { timeout: 15000 });
    const row = memberNameEl.closest('tr');
    expect(row).not.toBeNull();

    fireEvent.click(within(row as HTMLTableRowElement).getByRole('button', { name: /Edit/i }));

    expect(
      await screen.findByText('Edit Permissions — UI Tested Member', {}, { timeout: 10000 }),
    ).toBeTruthy();

    const cookCheckbox = screen.getByLabelText(/Cook View/i) as HTMLInputElement;
    if (!cookCheckbox.checked) {
      fireEvent.click(cookCheckbox);
    }
    expect(cookCheckbox.checked).toBe(true);

    fireEvent.change(screen.getByPlaceholderText('e.g. Appointed cycle co-manager'), {
      target: { value: 'Admin UI E2E RBAC check' },
    });

    fireEvent.click(screen.getByRole('button', { name: /Save Changes/i }));

    expect(
      await screen.findByText('Updated permissions for UI Tested Member', {}, { timeout: 15000 }),
    ).toBeTruthy();

    await waitFor(() => {
      const updatedRow = screen.getByText('UI Tested Member').closest('tr');
      expect(updatedRow).not.toBeNull();
      expect(within(updatedRow as HTMLTableRowElement).getByText(/Cook View/i)).toBeTruthy();
    });
  }, 20000);

  it('publishes a new effective-dated policy version on PoliciesPage', async () => {
    render(<TestAdminApp initialEntries={['/policies']} />);

    expect(
      await screen.findByText('Effective-Dated Policy Versions', {}, { timeout: 15000 }),
    ).toBeTruthy();

    const dateInput = screen.getByDisplayValue('2027-01-01');
    fireEvent.change(dateInput, { target: { value: '2027-02-01' } });

    fireEvent.click(screen.getByRole('button', { name: /Publish New Policy Version/i }));

    const matched = await screen.findAllByText(/Effective 2027-02-01/i, {}, { timeout: 15000 });
    expect(matched.length).toBeGreaterThan(0);
  }, 20000);

  it('displays audit events and acknowledges any unacknowledged alert on AuditLogsPage', async () => {
    render(<TestAdminApp initialEntries={['/audit']} />);

    const provisionEvents = await screen.findAllByText(
      'PROVISION_MEMBER_ACCOUNT',
      {},
      { timeout: 15000 },
    );
    expect(provisionEvents.length).toBeGreaterThan(0);

    const rbacEvents = await screen.findAllByText(
      'UPDATE_MEMBERSHIP_PERMISSIONS',
      {},
      { timeout: 15000 },
    );
    expect(rbacEvents.length).toBeGreaterThan(0);

    const ackButtons = screen.queryAllByRole('button', { name: /^Acknowledge$/i });
    for (const btn of ackButtons) {
      fireEvent.click(btn);
    }
    if (ackButtons.length > 0) {
      await waitFor(
        () => {
          expect(screen.queryAllByRole('button', { name: /^Acknowledge$/i })).toHaveLength(0);
        },
        { timeout: 15000 },
      );
    }
  }, 20000);

  it('renders all 3 CSV export cards and Google Sheets Live Sync on ExportsPage', async () => {
    render(<TestAdminApp initialEntries={['/exports']} />);

    expect(await screen.findByText('Governance Data Exports', {}, { timeout: 15000 })).toBeTruthy();
    expect(screen.getByText('Google Sheets Live Sync')).toBeTruthy();
    expect(screen.getByText('Memberships CSV')).toBeTruthy();
    expect(screen.getByText('Audit Events CSV')).toBeTruthy();
    expect(screen.getByText('Shared Bazar CSV')).toBeTruthy();
  }, 20000);
});
