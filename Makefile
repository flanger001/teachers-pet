DEPLOY_SERVER=mnemosyne
APP_NAME=teachers-pet
SHARE_DIR=/media/nfs/www/sites/$(APP_NAME)
TMP_DIR=~/tmp/$(APP_NAME)

build:
	npm run build -- --base=/teachers-pet

zip:
	zip -r site-v`cat version`.zip dist

tag:
	COMMIT_COUNT=$$(git rev-list origin/main..main --count) && git tag -a v`cat version` -m "`git log --format=%B -n $$COMMIT_COUNT`"
	git push --follow-tags origin main

sync:
	ssh $(DEPLOY_SERVER) "mkdir -p $(TMP_DIR)"
	scp -r dist/* "$(DEPLOY_SERVER):$(TMP_DIR)"
	ssh $(DEPLOY_SERVER) "sudo -iS rsync -rav --chmod=D0755,F644 --chown=1001:10 $(TMP_DIR)/* $(SHARE_DIR); rm -rf $(TMP_DIR)"

deploy: build zip tag sync
	gh release create v`cat version` --notes-from-tag
	gh release upload v`cat version` site-v`cat version`.zip
	rm site-v`cat version`.zip
