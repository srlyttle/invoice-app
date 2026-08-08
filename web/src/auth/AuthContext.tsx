import { createContext, useCallback, useContext, useState, type ReactNode } from "react";
import { authConfig } from "./authConfig";
import { generateCodeChallenge, generateCodeVerifier } from "./pkce";

interface AuthState {
  idToken: string | null;
  isAuthenticated: boolean;
  login: () => Promise<void>;
  logout: () => void;
  handleCallback: (code: string) => Promise<void>;
}

const AuthContext = createContext<AuthState | null>(null);

export function AuthProvider({ children }: { children: ReactNode }) {
  const [idToken, setIdToken] = useState<string | null>(null);

  const login = useCallback(async () => {
    const verifier = generateCodeVerifier();
    const challenge = await generateCodeChallenge(verifier);
    // Survives the redirect to Cognito and back; cleared once exchanged.
    sessionStorage.setItem("pkce_verifier", verifier);

    const params = new URLSearchParams({
      client_id: authConfig.clientId,
      response_type: "code",
      scope: "openid email profile",
      redirect_uri: authConfig.redirectUri,
      code_challenge: challenge,
      code_challenge_method: "S256",
    });

    window.location.href = `https://${authConfig.domain}/oauth2/authorize?${params.toString()}`;
  }, []);

  const handleCallback = useCallback(async (code: string) => {
    const verifier = sessionStorage.getItem("pkce_verifier");
    if (!verifier) {
      throw new Error("Missing PKCE verifier — login must start in this browser session");
    }
    sessionStorage.removeItem("pkce_verifier");

    const body = new URLSearchParams({
      grant_type: "authorization_code",
      client_id: authConfig.clientId,
      code,
      redirect_uri: authConfig.redirectUri,
      code_verifier: verifier,
    });

    const res = await fetch(`https://${authConfig.domain}/oauth2/token`, {
      method: "POST",
      headers: { "content-type": "application/x-www-form-urlencoded" },
      body,
    });

    if (!res.ok) {
      throw new Error(`Token exchange failed: ${res.status} ${await res.text()}`);
    }

    const tokens = (await res.json()) as { id_token: string };
    // The API's JWT authorizer checks the `aud` claim against the app
    // client ID. Cognito access tokens don't carry `aud` at all (they
    // carry `client_id` instead) — only the ID token does. Sending the
    // access token here would get every request rejected.
    setIdToken(tokens.id_token);
  }, []);

  const logout = useCallback(() => {
    setIdToken(null);
    const params = new URLSearchParams({
      client_id: authConfig.clientId,
      logout_uri: authConfig.redirectUri.replace(/\/callback$/, ""),
    });
    window.location.href = `https://${authConfig.domain}/logout?${params.toString()}`;
  }, []);

  return (
    <AuthContext.Provider value={{ idToken, isAuthenticated: idToken !== null, login, logout, handleCallback }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth(): AuthState {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error("useAuth must be used within AuthProvider");
  return ctx;
}
