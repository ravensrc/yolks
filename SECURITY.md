# Security policy

## Reporting a vulnerability

[Report a vulnerability privately](https://github.com/ravensrc/yolks/security/advisories/new). Include the image tag and digest, architecture, reproduction steps and expected impact. Remove credentials and server data from logs.

Please keep exploit details out of public issues until a fix is available.

## Supported images

Security updates cover the images in the [build catalogue](ci/catalog.mjs). Weekly rebuilds pick up upstream fixes. Review the Trivy report in the relevant [build run](https://github.com/ravensrc/yolks/actions/workflows/images.yml) before deployment.
