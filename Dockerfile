FROM python:3.13-slim

WORKDIR /app

# Refresh package indexes and install the latest available Debian security updates.
RUN apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt \
    && pip install --no-cache-dir --upgrade setuptools==84.1.0 msgpack==1.2.3 urllib3==2.8.0 \
    && python -c "import importlib.metadata as m; print('Security package versions:', {p: m.version(p) for p in ('setuptools', 'msgpack', 'urllib3')})"

COPY . .

EXPOSE 80

CMD ["gunicorn", "--bind", "0.0.0.0:80", "app:app"]
