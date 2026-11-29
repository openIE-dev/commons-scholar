import type { ReactNode } from "react";

export const metadata = {
  title: "Commons — grounded ideas (spoken + written)",
  description: "Ask anything; every answer is grounded in the commons with seekable citations.",
};

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="en">
      <body style={{ fontFamily: "system-ui, sans-serif", maxWidth: 760, margin: "0 auto", padding: 24 }}>
        {children}
      </body>
    </html>
  );
}
