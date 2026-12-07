FROM python:3.12.16-slim
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 CATALOG_PATH=/data/documentos.json
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt && adduser --disabled-password --gecos "" --uid 10001 appuser
COPY app.py .
COPY data/ /data/
USER 10001:10001
EXPOSE 5000
CMD ["python", "app.py"]
