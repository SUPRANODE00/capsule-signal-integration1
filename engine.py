from fastapi import FastAPI, Request
import subprocess, json, tempfile

app = FastAPI()

@app.post("/api/v1/pil/ingest")
async def pil_ingest(request: Request):
    body = await request.body()
    # Call shell-native bridge
    proc = subprocess.Popen(
        ["./bin/signal_bridge.sh", body.decode("utf-8")],
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True
    )
    out, err = proc.communicate()
    if proc.returncode != 0:
        return {"error": "bridge_failed", "stderr": err}
    return json.loads(out)
