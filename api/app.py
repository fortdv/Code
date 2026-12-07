"""API de catálogo de documentos con datos de ejemplo."""
import json
import os
from pathlib import Path
from flask import Flask, jsonify, request

app = Flask(__name__)


def cargar_documentos():
    ruta = Path(os.getenv("CATALOG_PATH", Path(__file__).parent / "data" / "documentos.json"))
    with ruta.open(encoding="utf-8") as archivo:
        return json.load(archivo)


DOCUMENTOS = cargar_documentos()


@app.get("/health")
def health():
    return jsonify({"status": "ok", "service": "api", "environment": os.getenv("APP_ENV", "local")}), 200


@app.get("/api/documentos")
def listar_documentos():
    categoria = request.args.get("categoria", "").strip().casefold()
    consulta = request.args.get("q", "").strip().casefold()
    resultados = DOCUMENTOS
    if categoria:
        resultados = [d for d in resultados if d["categoria"].casefold() == categoria]
    if consulta:
        resultados = [d for d in resultados if consulta in d["titulo"].casefold() or consulta in d["categoria"].casefold()]
    return jsonify({"total": len(resultados), "documentos": resultados}), 200


@app.get("/api/documentos/<identificador>")
def obtener_documento(identificador):
    documento = next((d for d in DOCUMENTOS if d["id"].casefold() == identificador.casefold()), None)
    if documento is None:
        return jsonify({"error": "Documento no encontrado"}), 404
    return jsonify(documento), 200


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
