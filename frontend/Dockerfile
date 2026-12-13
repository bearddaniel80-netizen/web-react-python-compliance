# syntax=docker/dockerfile:1.7
# ---------- deps ----------
FROM node:22-alpine AS deps

ENV GIT_BASE=github.com/bearddaniel80-netizen

RUN apk add --no-cache git

RUN git clone --depth=1 https://${GIT_BASE}/web-react-compliance.git

WORKDIR /build

RUN cp /web-react-compliance/frontend/package.json .

RUN --mount=type=cache,target=/root/.npm \
    npm install
# ---------- React library ----------
FROM deps AS lib

WORKDIR /components

RUN git clone --depth=1 \
    https://github.com/bearddaniel80-netizen/react-component-lib.git

# ---------- React build ----------
FROM deps AS react-runtime

WORKDIR /app

COPY --from=deps /build/node_modules ./node_modules

COPY --from=deps /web-react-compliance/frontend .
# To generate docs
# RUN npm run docs
RUN mkdir -p src/components

COPY --from=lib /components/react-component-lib src/components

RUN npm run build

# -------------- Python deps ------------
FROM python:3.12-slim AS python-deps

WORKDIR /build

COPY requirements.txt .

RUN --mount=type=cache,target=/root/.cache/pip \
    pip install \
    --prefix=/install \
    -r requirements.txt

# ------------- runtime --------------------
FROM python:3.12-slim AS runtime

COPY --from=python-deps /install /usr/local

WORKDIR /app

COPY python .

# Copy React production build into Spring Boot static resources
COPY --from=react-runtime \
    /app static

CMD [  "uvicorn",  "app:app",  "--host",  "0.0.0.0",  "--port",  "5000"]