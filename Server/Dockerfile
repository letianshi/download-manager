# Build from the project folder: docker build -f Server/Dockerfile -t flux-server .
FROM python:3.13-slim
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg && rm -rf /var/lib/apt/lists/*
COPY requirements.txt /tmp/
RUN pip install --no-cache-dir --no-deps --require-hashes -r /tmp/requirements.txt && rm /tmp/requirements.txt
COPY Server/server.py /app/Server/
COPY Source/transfer.py /app/Source/
COPY Remote/remote.html /app/Remote/
COPY Locale/*.tsv /app/Locale/
COPY LICENSE /app/
ENV DMS_DIR=/downloads DMS_DATA=/data PYTHONDONTWRITEBYTECODE=1 HOME=/tmp
EXPOSE 47822
CMD ["python3","/app/Server/server.py"]
