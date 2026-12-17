# RavenSRC Yolks

Linux container images for [RavenSRC](https://ravensrc.net) Panel and Wings. Each Egg selects a runtime image and a separate installer.

## Game and voice servers

| Server | Runtime | Installer |
| --- | --- | --- |
| ARK: Survival Evolved | `ghcr.io/ravensrc/games:source` | `ghcr.io/ravensrc/installers:debian` |
| Rust | `ghcr.io/ravensrc/games:rust` | `ghcr.io/ravensrc/installers:debian` |
| Hytale | `ghcr.io/ravensrc/games:hytale` | Depends on the Egg |
| Mumble | `ghcr.io/ravensrc/yolks:voice_mumble` | `ghcr.io/ravensrc/installers:alpine` |
| TeamSpeak 3 | `ghcr.io/ravensrc/yolks:debian` | `ghcr.io/ravensrc/installers:alpine` |

Game images target Linux amd64. Runtime, OS and installer images target Linux amd64 and arm64. Server software may have narrower platform support.

For a new Mumble installation on Alpine, install `mumble-server` and copy `/etc/mumble-server.ini` to `/mnt/server/murmur.ini`. Keep the existing file on reinstalls.

## Runtimes

Use `ghcr.io/ravensrc/yolks:<tag>`. Pin a version supported by your application.

| Runtime | Tags |
| --- | --- |
| Java | `java_8`, `java_11`, `java_17`, `java_21`, `java_25`, `java_27` |
| Node.js | `nodejs_22`, `nodejs_24`, `nodejs_26` |
| Python | `python_3.11`, `python_3.12`, `python_3.13`, `python_3.14`, `python_3.15` |
| Go | `go_1.26`, `go_1.27` |
| .NET | `dotnet_10`, `dotnet_11` |
| Other | `rust_1.100`, `bun_1.4`, `dart_3.14`, `erlang_29`, `elixir_1.20` |

The [catalogue](ci/catalog.mjs) lists OS images, installers and aliases. Only recipes listed there receive automated builds.

## Using an Egg

Set `docker_images` to the runtime choices and `script_container` to the installer. Installation scripts write to `/mnt/server`. Wings mounts the same files at `/home/container` when the server starts.

Check [anonymous pull access](https://github.com/ravensrc/yolks/actions/workflows/verify.yml) before deploying. A private package requires registry credentials on the Wings node.

## Development

Build and test on a Linux host with Docker and sudo.

```sh
docker build -f java/21/Dockerfile -t local:test java
bash ci/test.sh local:test java/21
```

Add recipes to the catalogue and version checks to [ci/test.sh](ci/test.sh). Pull requests run without publishing. [GitHub Actions](https://github.com/ravensrc/yolks/actions/workflows/images.yml) publishes affected images from `master` and refreshes the catalogue weekly.

## License

Based on [Pterodactyl Yolks](https://github.com/pterodactyl/yolks) by Matthew Penner and contributors. RavenSRC maintains this distribution under the [MIT license](LICENSE.md). Original notices, including the [Arma 3 license](games/arma3/LICENSE.txt), remain in place. Bundled software retains its own licenses.
