FROM python:3.13-slim

WORKDIR /app

# Apply current Debian security updates before installing application packages.
RUN apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

COPY . .

# Upgrade vulnerable Python packaging/runtime dependencies, then install the app.
RUN pip install --no-cache-dir --upgrade pip setuptools \
    && pip install --no-cache-dir -r requirements.txt \
    && pip install --no-cache-dir --upgrade msgpack urllib3

EXPOSE 80

CMD ["gunicorn","--bind", "0.0.0.0:80", "app:app"]
