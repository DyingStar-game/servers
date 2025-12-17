start-dev dev:
	docker compose up --build -d

stop-dev sd:
	docker compose down

start-local sl:
	# Starts the full stack (including Game Server) from local sources
	docker compose -f docker-compose.local.yml --env-file .env.local --profile gameserver up --build -d

stop-local sdl:
	docker compose -f docker-compose.local.yml --env-file .env.local --profile gameserver down