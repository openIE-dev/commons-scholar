import json
import threading
import unittest
from http.server import BaseHTTPRequestHandler, HTTPServer

from commons_scholar import CommonsScholarClient


class _MockHandler(BaseHTTPRequestHandler):
    def do_GET(self) -> None:
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(json.dumps({"method": "GET", "path": self.path}).encode("utf-8"))

    def do_POST(self) -> None:
        length = int(self.headers.get("Content-Length", "0"))
        body = json.loads(self.rfile.read(length).decode("utf-8")) if length else {}
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(json.dumps({"method": "POST", "path": self.path, "body": body}).encode("utf-8"))

    def log_message(self, fmt: str, *args: object) -> None:
        return


class TestCommonsScholarPythonSdk(unittest.TestCase):
    def test_all_protocol_and_reference_methods(self) -> None:
        srv = HTTPServer(("127.0.0.1", 0), _MockHandler)
        port = srv.server_address[1]
        t = threading.Thread(target=srv.serve_forever, daemon=True)
        t.start()
        try:
            c = CommonsScholarClient(f"http://127.0.0.1:{port}")
            r_ask = c.ask("40 nm RRAM", top=4)
            self.assertIn("q=40+nm+RRAM", r_ask["path"])

            r_chat = c.chat_completions("Check SI units")
            self.assertEqual(r_chat["path"], "/v1/chat/completions")
            self.assertEqual(r_chat["body"]["model"], "scholar-grounded")

            r_a2a = c.a2a_send("Verify C2PA")
            self.assertEqual(r_a2a["path"], "/a2a")
            self.assertEqual(r_a2a["body"]["method"], "message/send")

            r_acp = c.acp_run("Run ontology spine")
            self.assertEqual(r_acp["path"], "/acp/runs")

            r_vid = c.omni_video_align("rram")
            self.assertEqual(r_vid["path"], "/api/reference/omni-video-align?q=rram")

            r_lb = c.scholar_bench_leaderboard("Landauer")
            self.assertIn("mode=leaderboard", r_lb["path"])

            r_wl = c.walden_lineage("zenodo")
            self.assertEqual(r_wl["path"], "/api/reference/walden-lineage?q=zenodo")

            r_reg = c.sdk_registry()
            self.assertEqual(r_reg["path"], "/api/reference/sdk-registry")
        finally:
            srv.shutdown()
            srv.server_close()


if __name__ == "__main__":
    unittest.main()
