FROM python:3.13-slim

WORKDIR /app

# Apply Debian security updates.
RUN apt-get update \
    && apt-get full-upgrade -y \
    && rm -rf /var/lib/apt/lists/*

# Remove any pre-existing Python package metadata/modules from the base image
# before installing the explicitly patched application dependencies.
RUN find /usr/local/lib/python3.13/site-packages \
    -maxdepth 1 \
    \( -name 'urllib3' -o -name 'urllib3-*.dist-info' \
       -o -name 'msgpack' -o -name 'msgpack-*.dist-info' \
       -o -name 'setuptools' -o -name 'setuptools-*.dist-info' \) \
    -exec rm -rf {} +

COPY requirements.txt .

RUN python -m pip install --no-cache-dir --no-compile -r requirements.txt \
    && python -m pip check \
    && python -c "import setuptools, msgpack, urllib3; v = tuple(int(p) for p in urllib3.__version__.split('.')[:2]); assert v >= (2, 8), 'CVE-2026-97687 requires urllib3 >= 2.8.0, found ' + urllib3.__version__; print('Verified Python packages:', setuptools.__version__, msgpack.__version__, urllib3.__version__)" \
    && python -m pip show urllib3 msgpack setuptools

COPY . .

EXPOSE 80

CMD ["gunicorn", "--bind", "0.0.0.0:80", "app:app"]
