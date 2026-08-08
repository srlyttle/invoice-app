import { useState } from "react";
import { AuthProvider } from "./auth/AuthContext";
import { Callback } from "./pages/Callback";
import { Home } from "./pages/Home";

function Router() {
  const [view, setView] = useState<"home" | "callback">(
    window.location.pathname === "/callback" ? "callback" : "home",
  );

  if (view === "callback") {
    return (
      <Callback
        onDone={() => {
          window.history.replaceState({}, "", "/");
          setView("home");
        }}
      />
    );
  }
  return <Home />;
}

export default function App() {
  return (
    <AuthProvider>
      <Router />
    </AuthProvider>
  );
}
