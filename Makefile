.PHONY: help build up down restart logs shell composer artisan npm migrate fresh seed

# Colors
BLUE := \033[0;34m
GREEN := \033[0;32m
NC := \033[0m # No Color

help: ## Show this help message
	@echo '$(BLUE)Simple LMS - Docker Commands$(NC)'
	@echo ''
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "$(GREEN)%-20s$(NC) %s\n", $$1, $$2}'

build: ## Build all containers
	docker-compose build

up: ## Start all containers
	docker-compose up -d
	@echo '$(GREEN)✓ Containers started!$(NC)'
	@echo '$(BLUE)Native PHP:$(NC) http://localhost:8000'
	@echo '$(BLUE)Laravel:$(NC)    http://localhost:8001'
	@echo '$(BLUE)phpMyAdmin:$(NC) http://localhost:8080'
	@echo '$(BLUE)Vite:$(NC)       http://localhost:5173'

down: ## Stop and remove all containers
	docker-compose down

restart: ## Restart all containers
	docker-compose restart

logs: ## Show logs (all services)
	docker-compose logs -f

logs-laravel: ## Show Laravel logs
	docker-compose logs -f laravel

logs-mysql: ## Show MySQL logs
	docker-compose logs -f mysql

shell: ## Access Laravel container shell
	docker exec -it simple-lms-laravel bash

shell-native: ## Access Native PHP container shell
	docker exec -it simple-lms-native bash

mysql: ## Access MySQL CLI
	docker exec -it simple-lms-mysql mysql -u root -p

redis: ## Access Redis CLI
	docker exec -it simple-lms-redis redis-cli

composer: ## Run composer install
	docker exec -it simple-lms-laravel composer install

composer-update: ## Run composer update
	docker exec -it simple-lms-laravel composer update

artisan: ## Run artisan command (usage: make artisan cmd="migrate")
	docker exec -it simple-lms-laravel php artisan $(cmd)

npm-install: ## Install npm packages
	docker exec -it simple-lms-node npm install

npm-build: ## Build assets for production
	docker exec -it simple-lms-node npm run build

migrate: ## Run database migrations
	docker exec -it simple-lms-laravel php artisan migrate

fresh: ## Fresh migrate database (WARNING: deletes all data)
	docker exec -it simple-lms-laravel php artisan migrate:fresh

seed: ## Seed the database
	docker exec -it simple-lms-laravel php artisan db:seed

fresh-seed: ## Fresh migrate and seed
	docker exec -it simple-lms-laravel php artisan migrate:fresh --seed

key-generate: ## Generate application key
	docker exec -it simple-lms-laravel php artisan key:generate

cache-clear: ## Clear all caches
	docker exec -it simple-lms-laravel php artisan cache:clear
	docker exec -it simple-lms-laravel php artisan config:clear
	docker exec -it simple-lms-laravel php artisan route:clear
	docker exec -it simple-lms-laravel php artisan view:clear

optimize: ## Optimize application
	docker exec -it simple-lms-laravel php artisan optimize

setup: build up composer key-generate migrate ## Complete setup (first time)
	@echo '$(GREEN)✓ Setup completed!$(NC)'
	@echo '$(BLUE)Don\'t forget to configure your .env file!$(NC)'

clean: ## Remove all containers, volumes, and images
	docker-compose down -v
	docker system prune -af

ps: ## Show running containers
	docker-compose ps

stats: ## Show container stats
	docker stats