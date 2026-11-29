FROM python:3.13-slim

WORKDIR /app

# Install current security updates from the Debian repositories.
RUN apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 80

CMD ["gunicorn","--bind", "0.0.0.0:80", "app:app"]
