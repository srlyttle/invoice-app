import { useState } from "react";
import { authConfig } from "../auth/authConfig";
import { useAuth } from "../auth/AuthContext";

export function Home() {
  const { isAuthenticated, idToken, login, logout } = useAuth();
  const [sub, setSub] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const callHealth = async () => {
    setError(null);
    setSub(null);
    try {
      const res = await fetch(`${authConfig.apiEndpoint}/health`, {
        headers: { Authorization: `Bearer ${idToken}` },
      });
      if (!res.ok) throw new Error(`${res.status} ${res.statusText}`);
      const body = (await res.json()) as { sub: string };
      setSub(body.sub);
    } catch (err) {
      setError(String(err));
    }
  };

  if (!isAuthenticated) {
    return (
      <div>
        <h1>AutoQuote</h1>
        <button onClick={login}>Log in</button>
      </div>
    );
  }

  return (
    <div>
      <h1>AutoQuote</h1>
      <button onClick={logout}>Log out</button>
      <button onClick={callHealth}>Call /health</button>
      {sub && <p>Authenticated as: {sub}</p>}
      {error && <p>Error: {error}</p>}
    </div>
  );
}
