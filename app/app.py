import os
import http.server
import psycopg2
import config  # BAD: imports the hardcoded API key


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        try:
            conn = psycopg2.connect(host="db", dbname="portal", user="portal",
                                    password=os.environ["DB_PASSWORD"], connect_timeout=3)
            conn.close()
            body, code = "Student portal: connected to database\n", 200
        except Exception as e:
            body, code = f"Database connection failed: {type(e).__name__}\n", 500
        self.send_response(code)
        self.send_header("Content-Type", "text/plain")
        self.end_headers()
        self.wfile.write(body.encode())


print("Student portal listening on port 8000")
http.server.HTTPServer(("", 8000), Handler).serve_forever()
