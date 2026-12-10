
import { useState } from 'react';

import Login from './pages/Login';
import SuperAdminDashboard from './pages/SuperAdminDashboard';
import SchoolAdminDashboard from './pages/SchoolAdminDashboard';

function App() {
  const [userRole, setUserRole] = useState<string | null>(null);

  if (!userRole) {
    return (
      <Login onLoginSuccess={(role) => setUserRole(role)} />
    );
  }

  return (
    <>
      {userRole === 'super_admin' && <SuperAdminDashboard />}

      {userRole === 'school_admin' && <SchoolAdminDashboard />}
    </>
  );
}

export default App;
