# Pinned to a dated OpenSCAD nightly so rebuilds don't silently change part geometry.
# This is the build hardware-forge:local was made from (OpenSCAD 2026.11.09).
# To update: docker build --build-arg OPENSCAD_TAG=dev.<YYYY-MM-DD> .
ARG OPENSCAD_TAG=dev.2026-11-09
FROM openscad/openscad:${OPENSCAD_TAG}

ENV DEBIAN_FRONTEND=noninteractive

# Install Python & FastAPI inside the OpenSCAD dev image
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    git \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Install BOSL2 into OpenSCAD's global library path
# Pinned to a known-good commit so rebuilds don't silently change part geometry.
# To update: docker build --build-arg BOSL2_REF=<new commit sha> .
ARG BOSL2_REF=8158a70535ac09fd6d84235a168610f941e10217
RUN mkdir -p /usr/share/openscad/libraries/BOSL2 && \
    cd /usr/share/openscad/libraries/BOSL2 && \
    git init -q && \
    git remote add origin https://github.com/BelfrySCAD/BOSL2.git && \
    git fetch -q --depth 1 origin "$BOSL2_REF" && \
    git checkout -q FETCH_HEAD

RUN pip3 install --no-cache-dir --break-system-packages fastapi uvicorn pydantic

ENV PYTHONUNBUFFERED=1

WORKDIR /app
COPY ./app /app
# The generators are built in, so the published image works on its own. docker-compose.yml still mounts
# ./generators over this, so a local checkout uses (and live-reloads) its own copies.
COPY ./generators /generators

LABEL org.opencontainers.image.source="https://github.com/SocialSparky/hardware-forge" \
      org.opencontainers.image.description="Self-hosted designer for 3D-printable hardware (OpenSCAD + BOSL2)" \
      org.opencontainers.image.licenses="NOASSERTION"

EXPOSE 8095

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8095"]
