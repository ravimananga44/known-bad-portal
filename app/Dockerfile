# BAD: outdated base image, so Trivy should report known vulnerabilities
FROM python:3.8-slim
# BAD: secret baked into the image
ENV EMAIL_API_KEY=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
RUN pip install --no-cache-dir psycopg2-binary
WORKDIR /app
COPY app.py config.py ./
# BAD: no USER line, so the container runs as root
CMD ["python", "-u", "app.py"]
