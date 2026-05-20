import React from "react";
import { createRoot } from "react-dom/client";
import "./style.css";

function App() {
  return (
    <main className="shell">
      <section className="panel">
        <p className="eyebrow">JuliOS Web Lab</p>
        <h1>Ready to build and audit with intent.</h1>
        <p className="copy">
          This starter is tuned for fast local prototypes inside JuliOS.
        </p>
        <div className="commands">
          <code>julios serve</code>
          <code>julios audit headers http://localhost:8080</code>
        </div>
      </section>
    </main>
  );
}

createRoot(document.getElementById("root")).render(<App />);
