.PHONY: webdev
webdev:
	flutter run -d web-server \
		--dart-define AWS_ACCESS_KEY_ID=$(AWS_ACCESS_KEY_ID) \
		--dart-define AWS_SECRET_ACCESS_KEY=$(AWS_SECRET_ACCESS_KEY) \
		--dart-define SECRET_ID=$(SECRET_ID) \
		--dart-define AWS_DEFAULT_REGION=$(AWS_DEFAULT_REGION) \
		--dart-define RUNNING_APK=false

.PHONY: build-json-parsers
build-json-parsers:
	flutter pub run build_runner build --delete-conflicting-outputs

.PHONY: apk
apk:
	flutter build apk \
		--dart-define AWS_ACCESS_KEY_ID=$(AWS_ACCESS_KEY_ID) \
		--dart-define AWS_SECRET_ACCESS_KEY=$(AWS_SECRET_ACCESS_KEY) \
		--dart-define SECRET_ID=$(SECRET_ID) \
		--dart-define AWS_DEFAULT_REGION=$(AWS_DEFAULT_REGION) \
		--dart-define RUNNING_APK=true

