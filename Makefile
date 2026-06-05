APP_NAME=fastapi-template
PORT=8000
REGISTRY_HOST?=89.169.38.248:5000
REGISTRY_USER?=admin
REGISTRY_PASSWORD?=
IMAGE_TAG?=latest
IMAGE_NAME=$(REGISTRY_HOST)/$(APP_NAME):$(IMAGE_TAG)

.PHONY: install run dev registry-login docker-build bp docker-tag docker-push docker-run docker-stop clean

install:
	pip install -r requirements.txt

run:
	uvicorn main:app --host 0.0.0.0 --port $(PORT)

dev:
	uvicorn main:app --reload --host 0.0.0.0 --port $(PORT)

registry-login:
	@if "$(REGISTRY_PASSWORD)"=="" (echo REGISTRY_PASSWORD is required && exit 1)
	@echo "$(REGISTRY_PASSWORD)" | docker login $(REGISTRY_HOST) -u "$(REGISTRY_USER)" --password-stdin

docker-build:
	docker build -t $(APP_NAME) .

bp: docker-build

docker-tag:
	docker tag $(APP_NAME) $(IMAGE_NAME)

docker-push: docker-build docker-tag
	docker push $(IMAGE_NAME)

docker-run:
	docker run --rm --name $(APP_NAME) -p $(PORT):8000 --env-file .env $(APP_NAME)

docker-stop:
	docker stop $(APP_NAME)

clean:
	python -c "from pathlib import Path; import shutil; [shutil.rmtree(p) for p in Path('.').rglob('__pycache__')]"
