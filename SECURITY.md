# Security and release review

Report suspected vulnerabilities privately through [repository security](https://github.com/ravensrc/yolks/security) if reporting is enabled, or contact a RavenSRC maintainer privately. Include the image digest, platform, relevant Egg settings and a minimal reproduction. Remove credentials and server data.

## December 17, 2026 scan

These counts describe the amd64 builds scanned by Trivy 0.77.0 before publishing. The scanner reports package findings. Multiple packages can share one advisory. A zero means no high or critical findings in that scan. It does not cover other severities, runtime downloads, mounted server files or the arm64 filesystem. A successful build does not mean security clearance.

The scan column links to the build that produced the report. Each scan artifact includes findings.tsv and scan.json for 14 days. The table below lists packages for which Trivy reported a fixed upstream version. Where the column is empty, the scanner supplied no fixed version for the remaining findings.

| Image | Critical | High | Fix listed for | Build |
| --- | ---: | ---: | --- | --- |
| installers:alpine | 0 | 0 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50090639289) |
| installers:debian | 4 | 127 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50092062300) |
| installers:debian_bookworm | 4 | 127 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50092062300) |
| installers:ubuntu | 0 | 0 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50092062300) |
| oses:alpine | 0 | 0 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50091504407) |
| oses:alpine_tini | 0 | 0 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50090639289) |
| oses:debian | 28 | 724 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50090639289) |
| oses:debian_bookworm | 28 | 724 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50090639289) |
| oses:debian_trixie | 4 | 167 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50093351510) |
| oses:ubuntu_24.04 | 42 | 545 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50092483422) |
| yolks:java_8 | 0 | 0 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50092062300) |
| yolks:java_11 | 0 | 0 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50092062300) |
| yolks:java_17 | 0 | 0 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50092062300) |
| yolks:java_21 | 0 | 0 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50092062300) |
| yolks:java_25 | 0 | 0 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50092062300) |
| yolks:java_27 | 0 | 6 | stdlib | [scan](https://github.com/ravensrc/yolks/actions/runs/50092062300) |
| yolks:go_1.26 | 0 | 0 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50090639289) |
| yolks:go_1.27 | 0 | 0 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50090639289) |
| yolks:nodejs_22 | 7 | 194 | tar | [scan](https://github.com/ravensrc/yolks/actions/runs/50095156622) |
| yolks:nodejs_24 | 7 | 194 | tar | [scan](https://github.com/ravensrc/yolks/actions/runs/50093351510) |
| yolks:nodejs_26 | 7 | 194 | tar | [scan](https://github.com/ravensrc/yolks/actions/runs/50093351510) |
| yolks:python_3.12 | 23 | 669 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50093351510) |
| yolks:python_3.13 | 23 | 670 | setuptools | [scan](https://github.com/ravensrc/yolks/actions/runs/50095156622) |
| yolks:python_3.14 | 7 | 123 | setuptools | [scan](https://github.com/ravensrc/yolks/actions/runs/50093351510) |
| yolks:python_3.15 | 7 | 123 | setuptools | [scan](https://github.com/ravensrc/yolks/actions/runs/50093755395) |
| yolks:dotnet_10 | 0 | 1 | Microsoft.Bcl.Cryptography | [scan](https://github.com/ravensrc/yolks/actions/runs/50093755395) |
| yolks:dotnet_11 | 0 | 8 | golang.org/x/net, stdlib | [scan](https://github.com/ravensrc/yolks/actions/runs/50093974634) |
| yolks:python_3.11 | 0 | 0 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50093351510) |
| yolks:rust_latest | 7 | 122 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50092555100) |
| yolks:erlang_29 | 0 | 0 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50093351510) |
| yolks:bun_latest | 7 | 172 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50092483422) |
| yolks:dart_stable | 5 | 85 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50092483422) |
| yolks:elixir_latest | 6 | 94 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50092483422) |
| games:source | 8 | 232 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50090639289) |
| games:hytale | 0 | 0 |  | [scan](https://github.com/ravensrc/yolks/actions/runs/50092062300) |

## Interpreting remaining findings

- The distribution upgrades address available package fixes. Bookworm carries more unresolved findings than Trixie in these builds. The Bookworm tags remain available for software with older library requirements. Test a compatible newer image before deploying. Avoid mixing Ubuntu libraries into Debian or installing packages from unsigned archives.
- Trivy can flag code inside other products. Examples include tar inside npm, setuptools metadata in pip, Go libraries in Ubuntu's Pebble binary and Microsoft.Bcl.Cryptography inside the SDK's dotnet-user-jwts tool. An upstream library version may exist even when the vendor has not shipped a compatible bundle. Replacing those files individually can break the owning tool. Review the vendor release and rescan before accepting the risk.
- Critical findings need individual review against distribution advisories and the actual server workload. The table records scanner results, not confirmed exploitability. Do not infer that unlisted compatibility recipes were audited through the release workflow.
- The trusted Egg author controls STARTUP. A shell still executes that command. Quote placeholders and restrict command editing. Run untrusted services with Wings isolation, separate server users and no extra capabilities. The installer runs as root inside a separate container and should run only trusted scripts.

## Distribution review

The original MIT notices cover repository code. Review the specific image SBOM and upstream notices for distribution packages, Temurin, Microsoft SDKs and language tools. Preserve package copyright files and satisfy any applicable source distribution requirements. Neither an OCI license label nor this inventory establishes redistribution clearance. Game content and optional plugins installed at startup require separate review. No game server data is bundled by the Source or Hytale recipe.

## Critical findings and high findings with a listed fix

The following index groups the above reports by advisory. Other high findings are included in the per-image counts and scan artifacts.

| Severity and advisory | Packages | Images |
| --- | --- | --- |
| CRITICAL CVE-2019-16224 | liblmdb0 | yolks:bun_latest, yolks:dart_stable, yolks:elixir_latest, yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26, yolks:python_3.12, yolks:python_3.13, yolks:python_3.14, yolks:python_3.15, yolks:rust_latest |
| CRITICAL CVE-2019-16225 | liblmdb0 | yolks:bun_latest, yolks:dart_stable, yolks:elixir_latest, yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26, yolks:python_3.12, yolks:python_3.13, yolks:python_3.14, yolks:python_3.15, yolks:rust_latest |
| CRITICAL CVE-2019-16227 | liblmdb0 | yolks:bun_latest, yolks:dart_stable, yolks:elixir_latest, yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26, yolks:python_3.12, yolks:python_3.13, yolks:python_3.14, yolks:python_3.15, yolks:rust_latest |
| CRITICAL CVE-2023-45853 | lib32z1, zlib1g, zlib1g-dev | games:source, installers:debian, installers:debian_bookworm, oses:debian, oses:debian_bookworm, yolks:python_3.12, yolks:python_3.13 |
| CRITICAL CVE-2023-6879 | libaom3 | games:source, oses:debian, oses:debian_bookworm, yolks:python_3.12, yolks:python_3.13 |
| CRITICAL CVE-2025-47917 | libmbedcrypto7 | oses:debian, oses:debian_bookworm, yolks:python_3.12, yolks:python_3.13 |
| CRITICAL CVE-2025-7458 | libsqlite3-0, libsqlite3-dev, sqlite3 | games:source, oses:debian, oses:debian_bookworm, yolks:python_3.12, yolks:python_3.13 |
| CRITICAL CVE-2026-100026 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-102267 | python3-jwt | oses:debian, oses:debian_bookworm |
| CRITICAL CVE-2026-102268 | python3-jwt | oses:debian, oses:debian_bookworm |
| CRITICAL CVE-2026-115490 | libmbedcrypto16, libmbedcrypto7 | oses:debian, oses:debian_bookworm, oses:debian_trixie, yolks:bun_latest, yolks:elixir_latest, yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26, yolks:python_3.12, yolks:python_3.13, yolks:python_3.14, yolks:python_3.15, yolks:rust_latest |
| CRITICAL CVE-2026-116375 | libmbedcrypto16, libmbedcrypto7 | oses:debian, oses:debian_bookworm, oses:debian_trixie, yolks:bun_latest, yolks:elixir_latest, yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26, yolks:python_3.12, yolks:python_3.13, yolks:python_3.14, yolks:python_3.15, yolks:rust_latest |
| CRITICAL CVE-2026-135736 | ffmpeg, libavcodec59, libavdevice59, libavfilter8, libavformat59, libavutil57, libpostproc56, libswresample4, libswscale6 | oses:debian, oses:debian_bookworm, yolks:python_3.12, yolks:python_3.13 |
| CRITICAL CVE-2026-138814 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-138816 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-139096 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-139103 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-139112 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-139113 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-139115 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-139150 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-139159 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-139281 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-139316 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-139565 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-139590 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-139801 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-143060 | linux-libc-dev | games:source, oses:debian, oses:debian_bookworm, oses:debian_trixie, yolks:bun_latest, yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26, yolks:python_3.12, yolks:python_3.13, yolks:python_3.14, yolks:python_3.15, yolks:rust_latest |
| CRITICAL CVE-2026-143099 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-143136 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-143137 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-143201 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-143205 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-143234 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-143253 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-143290 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-143346 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-143490 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-145924 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-34873 | libmbedcrypto7 | oses:debian, oses:debian_bookworm, yolks:python_3.12, yolks:python_3.13 |
| CRITICAL CVE-2026-34875 | libmbedcrypto7 | oses:debian, oses:debian_bookworm, yolks:python_3.12, yolks:python_3.13 |
| CRITICAL CVE-2026-58016 | libglib2.0-0, libglib2.0-bin, libglib2.0-data | games:source, installers:debian, installers:debian_bookworm, oses:debian, oses:debian_bookworm, yolks:python_3.12, yolks:python_3.13 |
| CRITICAL CVE-2026-60002 | openssh-client | oses:debian, oses:debian_bookworm, yolks:dart_stable |
| CRITICAL CVE-2026-6653 | libxml2 | games:source, installers:debian, installers:debian_bookworm, oses:debian, oses:debian_bookworm, oses:debian_trixie, yolks:bun_latest, yolks:dart_stable, yolks:elixir_latest, yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26, yolks:python_3.12, yolks:python_3.13, yolks:python_3.14, yolks:python_3.15, yolks:rust_latest |
| CRITICAL CVE-2026-99287 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-99306 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-99310 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-99343 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-99344 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-99355 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-99362 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-99366 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-99441 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-99460 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-99540 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-99590 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-99676 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-99852 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-99890 | linux-libc-dev | oses:ubuntu_24.04 |
| CRITICAL CVE-2026-99896 | linux-libc-dev | oses:ubuntu_24.04 |
| HIGH CVE-2025-47273 | setuptools | yolks:python_3.13, yolks:python_3.14, yolks:python_3.15 |
| HIGH CVE-2026-128145 | Microsoft.Bcl.Cryptography | yolks:dotnet_10 |
| HIGH CVE-2026-140118 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140119 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140229 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140230 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140231 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140234 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140235 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140236 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140238 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140239 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140240 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140241 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140242 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140244 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140245 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140246 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140247 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140248 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140249 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140250 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140251 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-140252 | tar | yolks:nodejs_22, yolks:nodejs_24, yolks:nodejs_26 |
| HIGH CVE-2026-97044 | golang.org/x/net, stdlib | yolks:dotnet_11, yolks:java_27 |
| HIGH CVE-2026-97047 | golang.org/x/net, stdlib | yolks:dotnet_11, yolks:java_27 |
| HIGH CVE-2026-97048 | stdlib | yolks:dotnet_11, yolks:java_27 |
| HIGH CVE-2026-97049 | stdlib | yolks:dotnet_11, yolks:java_27 |
| HIGH CVE-2026-97050 | stdlib | yolks:dotnet_11, yolks:java_27 |
| HIGH CVE-2026-97053 | stdlib | yolks:dotnet_11, yolks:java_27 |
