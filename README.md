# RavenSRC Yolks

Linux container recipes for [RavenSRC](https://ravensrc.net) Panel and Wings. An Egg selects a runtime for each server and a separate container for installation. No Nest configuration is needed.

## Release targets

The [December 17 UTC inventory](https://github.com/ravensrc/yolks/actions/runs/50142166741) contained all 55 tags, including aliases. All four packages were private. Check the [anonymous pull results](https://github.com/ravensrc/yolks/actions/workflows/verify.yml) and [security review](SECURITY.md) before migrating servers. Prefix each reference with `ghcr.io/ravensrc/`.

| Package | Tags |
| --- | --- |
| yolks | java_8, java_11, java_17, java_21, java_25, java_27 |
| yolks | nodejs_22, nodejs_24, nodejs_26 |
| yolks | python_3.11, python_3.12, python_3.13, python_3.14, python_3.15 |
| yolks | go_1.26, go_1.27, dotnet_10, dotnet_11 |
| yolks | rust_1.100, bun_1.4, dart_3.14, erlang_29, elixir_1.20 |
| installers | alpine, debian, debian_bookworm, ubuntu |
| oses | alpine, alpine_tini, debian, debian_bookworm, debian_trixie, ubuntu_24.04 |
| games | source, hytale |

The [authenticated pull test](https://github.com/ravensrc/yolks/actions/runs/50095181725) exercised 35 amd64 images and 33 emulated arm64 images on December 17, 2026. It used synthetic startup commands, without a live Wings node or game server. Games target linux/amd64. Other rows target linux/amd64 and linux/arm64. OS tags are also built under yolks for compatibility. Debian defaults to Bookworm. Intel-only Steam libraries are omitted from ARM installers.

For new deployments use the application's supported major. Java 25, Node 26 and .NET 10 are the LTS alias targets. The latest aliases track Java 27, Node 26, Python 3.15, Go 1.27 and .NET 11. Use versioned tags for servers. The [catalog](ci/catalog.mjs) defines aliases such as `java_lts` and `go_latest`. Java 8 and 11 use updated Temurin builds. Test older Forge packs for manifest compatibility before migration.

Other directories retain upstream recipes for reference and compatibility testing. They are outside the release matrix. This includes EOL Python 2, Node 20 and older, retired .NET SDKs, OpenJ9 variants and community recipes with additional download or licensing requirements. Do not assume these recipes build or receive patches.

## Configure an Egg

Set the appropriate value in `docker_images`, for example `ghcr.io/ravensrc/yolks:java_21`. Update the server's selected image as well. Set `script_container` independently, for example `ghcr.io/ravensrc/installers:debian`. Installation scripts write to `/mnt/server`. Wings mounts those files at `/home/container` for runtime. Keep server state there and temporary data in `/tmp`. The runtime must work with a numeric UID and GID and a read-only root.

Wings passes the trusted Egg command in STARTUP. Quote placeholders containing user data, for example `exec java -jar "{{SERVER_JARFILE}}"`. Use exec for the final long-running process. Avoid inserting untrusted input into shell source. Do not put secrets in command lines.

## Development and releases

Build from the family context, or the individual directory for games and OS images.

```sh
docker build -f java/21/Dockerfile -t local:test java
bash ci/test.sh local:test java/21
node ci/catalog.mjs
```

The Linux smoke test needs Docker, sudo and a dedicated runner. Add new versions in a sibling directory, register the path and version probe in ci, and submit a pull request with compatibility and license notes. Pull requests validate changed targets without publishing. Pushes to master publish affected images. Weekly builds refresh all targets. Inspect individual jobs and Trivy artifacts before promotion to servers. Scans report high and critical findings and do not block based on severity.

Use GitHub CLI to [test selected recipes without publishing](https://github.com/ravensrc/yolks/actions/runs/50141678442).

```sh
gh workflow run images.yml -R ravensrc/yolks -f images=java/21,installers/debian -f validate_only=true
```

Omit `validate_only` to publish from master. Leaving `images` empty selects the entire release catalogue. Hytale uses the published Java 25 base for releases. Credential-free validation builds that base from the same checkout. When an Egg enables the optional SourceQuery plugin, startup requires a release asset with a matching SHA-256 digest. A failed check stops startup and preserves any existing plugin.

The [registry smoke tests](https://github.com/ravensrc/yolks/actions/workflows/pull.yml) pull published images with read-only package access and run the same probes on amd64 and emulated arm64. A separate job checks anonymous manifest access and pulls one image per package without logging in. GitHub package administrators manage visibility separately for [yolks](https://github.com/orgs/ravensrc/packages/container/package/yolks), [installers](https://github.com/orgs/ravensrc/packages/container/package/installers), [oses](https://github.com/orgs/ravensrc/packages/container/package/oses) and [games](https://github.com/orgs/ravensrc/packages/container/package/games). Changing package visibility does not require making this repository public.

## Attribution

Derived from [Pterodactyl Yolks](https://github.com/pterodactyl/yolks) by Matthew Penner and contributors under the [MIT license](LICENSE.md). RavenSRC maintains the changes in this repository. Original source notices and the [Arma 3 license](games/arma3/LICENSE.txt) remain in place. The repository license covers recipes. Base images, packages, SDKs and game software retain their own terms. Review supplier notices, source availability obligations and game distribution rights before adding software. Install game content separately through authorized channels.
