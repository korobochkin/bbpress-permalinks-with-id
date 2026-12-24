vendor: composer.json composer.lock
	composer install --no-scripts --no-interaction --no-progress --classmap-authoritative

vendor-update:
	@DEV_DEPENDENCIES="psalm/plugin-phpunit humanmade/psalm-plugin-wordpress vimeo/psalm"; \
	composer remove --dev $$DEV_DEPENDENCIES; \
	composer require --dev $$DEV_DEPENDENCIES
