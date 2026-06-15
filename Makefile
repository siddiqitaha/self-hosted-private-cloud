.PHONY: up down logs restart config backup pull

up:        ## start the stack
	docker compose up -d

down:      ## stop the stack
	docker compose down

restart:   ## restart the stack
	docker compose restart

logs:      ## tail logs
	docker compose logs -f --tail=100

config:    ## validate compose + show resolved config
	docker compose --env-file .env.example config

pull:      ## pull latest images
	docker compose pull

backup:    ## back up all volumes
	./scripts/backup.sh
