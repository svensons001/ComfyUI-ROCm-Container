FROM rocm/pytorch:rocm7.0.2_ubuntu24.04_py3.13_pytorch_release_2.9.1

ARG COMFYUI_REF=master

ENV DEBIAN_FRONTEND=noninteractive \
    PIP_NO_CACHE_DIR=1 \
    PYTHONUNBUFFERED=1

RUN apt-get update \
    && apt-get install -y --no-install-recommends git ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && git clone https://github.com/comfyanonymous/ComfyUI.git /opt/ComfyUI \
    && git -C /opt/ComfyUI checkout "${COMFYUI_REF}" \
    && python -m pip install --no-cache-dir -r /opt/ComfyUI/requirements.txt

WORKDIR /opt/ComfyUI

CMD ["python", "main.py", "--listen", "0.0.0.0", "--port", "8188", "--output-directory", "/workspace/output", "--input-directory", "/workspace/input", "--user-directory", "/workspace/user"]
