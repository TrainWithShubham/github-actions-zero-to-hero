FROM python:3.13-slim

WORKDIR /app

# Apply Debian security updates, then remove vulnerable distro Python packages.
# The application uses the separately installed /usr/local Python from the official image.
RUN apt-get update \
    && apt-get full-upgrade -y \
    && apt-get purge -y python3-msgpack python3-setuptools python3-urllib3 \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .

RUN python -m pip install --no-cache-dir -r requirements.txt \
    && python -m pip check \
    && python -c "import setuptools, msgpack, urllib3; print('Verified Python packages:', setuptools.__version__, msgpack.__version__, urllib3.__version__)"

COPY . .

EXPOSE 80

CMD ["gunicorn", "--bind", "0.0.0.0:80", "app:app"]
