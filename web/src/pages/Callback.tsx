import { useEffect, useState } from "react";
import { useAuth } from "../auth/AuthContext";

export function Callback({ onDone }: { onDone: () => void }) {
  const { handleCallback } = useAuth();
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const code = new URLSearchParams(window.location.search).get("code");
    if (!code) {
      setError("No authorization code in callback URL");
      return;
    }
    handleCallback(code)
      .then(onDone)
      .catch((err: unknown) => setError(String(err)));
  }, [handleCallback, onDone]);

  if (error) return <p>Login failed: {error}</p>;
  return <p>Signing in…</p>;
}
