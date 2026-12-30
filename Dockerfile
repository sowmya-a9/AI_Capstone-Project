FROM node:22-alpine AS client-build
WORKDIR /app/client
COPY client/package*.json ./
RUN npm ci
COPY client/ ./
RUN npm run build
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt gunicorn
COPY backend/ ./backend/
COPY run_app.py .
COPY --from=client-build /app/client/dist ./client/dist
ENV DEBUG=False
CMD ["sh", "-c", "gunicorn --chdir backend --bind 0.0.0.0:$PORT 'app:create_app()'"]
