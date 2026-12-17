#!/bin/bash
set -eo pipefail

cd /home/container

# If HYTALE_SERVER_SESSION_TOKEN isn't set, assume the user will log in themselves, rather than a host's GSP
if [[ -z "$HYTALE_SERVER_SESSION_TOKEN" ]]; then

	echo -e "Checking for Hytale server update..."

	if [[ -f version ]]; then
		curversion=$(./hytale-downloader/hytale-downloader-linux -patchline "$HYTALE_PATCHLINE" -print-version | tee /dev/tty)
	fi

	if ! [[ -e version ]] || [ "$curversion" != "$(cat "version")" ]; then
		if [[ -f version ]]; then
			echo -e "New update available, downloading version $curversion..."
		fi

		./hytale-downloader/hytale-downloader-linux -patchline "$HYTALE_PATCHLINE" -download-path HytaleServer.zip

		# Write the current version if it wasn't set before
		if [[ -z "$curversion" ]]; then
			curversion=$(./hytale-downloader/hytale-downloader-linux -patchline "$HYTALE_PATCHLINE" -print-version | tee /dev/tty)
		fi

		unzip -o HytaleServer.zip -d .
		rm -f HytaleServer.zip
		echo "$curversion" > version
	fi

elif [[ -f "HytaleMount/HytaleServer.zip" ]]; then
	unzip -o HytaleMount/HytaleServer.zip -d .
elif [[ -f "HytaleMount/Assets.zip" ]]; then
	ln -s -f HytaleMount/Assets.zip Assets.zip
elif [[ -f "Server/Assets.zip" ]]; then
	ln -s -f Server/Assets.zip Assets.zip
elif [[ -f "HytaleServer.zip" ]]; then
	unzip -o HytaleServer.zip -d .
fi

if [ "${INSTALL_SOURCEQUERY_PLUGIN}" == "1" ]; then
	mkdir -p mods
	asset=$(curl -fsSL --retry 2 https://api.github.com/repos/physgun-com/hytale-sourcequery/releases/latest |
		jq -ce '.assets[] | select(.name == "sourcequery.jar")')
	url=$(jq -er '.browser_download_url' <<< "$asset")
	digest=$(jq -er '.digest' <<< "$asset")
	if [[ $url != https://github.com/physgun-com/hytale-sourcequery/releases/download/*/sourcequery.jar ||
	      ! $digest =~ ^sha256:[a-f0-9]{64}$ ]]; then
		echo "RavenSRC could not verify the SourceQuery release metadata" >&2
		exit 1
	fi
	plugin=$(mktemp mods/.sourcequery.XXXXXX)
	trap 'rm -f "$plugin"' EXIT
	curl --proto '=https' -fsSL --retry 2 -o "$plugin" "$url"
	printf '%s  %s\n' "${digest#sha256:}" "$plugin" | sha256sum -c -
	mv -f "$plugin" mods/hytale-sourcequery.jar
	trap - EXIT
fi

if [[ -f config.json && -n "$HYTALE_MAX_VIEW_RADIUS" ]]; then
	jq --arg radius "$HYTALE_MAX_VIEW_RADIUS" '.MaxViewRadius = ($radius | tonumber)' config.json > config.tmp.json
	mv config.tmp.json config.json
fi

if [[ "${HYTALE_NO_GSP_AUTH}" == "1" ]]; then
	unset HYTALE_SERVER_SESSION_TOKEN
	unset HYTALE_SERVER_IDENTITY_TOKEN
fi

exec /java.sh "$@"
