.PHONY: webdev
webdev:
	flutter run -d web-server

.PHONY: build-json-parsers
build-json-parsers:
	flutter pub run build_runner build --delete-conflicting-outputs

.PHONY: apk
apk:
	flutter build apk

