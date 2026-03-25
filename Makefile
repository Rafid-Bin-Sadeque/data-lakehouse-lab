.PHONY: setup start stop restart clean logs status

# ─── Step 1: Download JARs (do this once before starting) ────────────────────
setup:
	@chmod +x scripts/download_jars.sh
	@./scripts/download_jars.sh

# ─── Step 2: Start the cluster ────────────────────────────────────────────────
start:
	@docker compose up -d --build
	@echo ""
	@echo "Cluster is starting. Wait ~20 seconds then open:"
	@echo ""
	@echo "  Jupyter Lab   → http://localhost:8888"
	@echo "  Spark UI      → http://localhost:8080  (master)"
	@echo "  Worker 1 UI   → http://localhost:8081"
	@echo "  Worker 2 UI   → http://localhost:8082"
	@echo "  MinIO Console → http://localhost:9001  (minioadmin / minioadmin123)"
	@echo "  Nessie API    → http://localhost:19120/api/v1/trees"
	@echo ""

stop:
	docker compose down

restart:
	docker compose down && docker compose up -d --build

# Destroy everything including MinIO data (start fresh)
clean:
	docker compose down -v
	@echo "All containers and volumes removed."

logs:
	docker compose logs -f

# Show which containers are running and healthy
status:
	docker compose ps
