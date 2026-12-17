import { execFileSync } from 'node:child_process'
import { existsSync, readFileSync } from 'node:fs'

const families = {
  installers: 'alpine debian debian_bookworm ubuntu',
  oses: 'alpine alpine_tini debian debian_bookworm debian_trixie ubuntu_24.04',
  java: '8 11 17 21 25 27',
  go: '1.26 1.27',
  nodejs_debian: '22 24 26',
  python_debian: '3.12 3.13 3.14 3.15',
  dotnet: '10 11',
  python: '3.11',
  rust: 'latest',
  erlang: '29',
  bun: 'latest',
  dart: 'stable',
  elixir: 'latest',
  voice: 'mumble',
  games: 'source hytale rust'
}
const aliases = {
  rust_latest: 'rust_1.100', bun_latest: 'bun_1.4', dart_stable: 'dart_3.14',
  elixir_latest: 'elixir_1.20', 'ubuntu_24.04': 'ubuntu',
  java_25: 'java_lts', java_27: 'java_latest', 'go_1.27': 'go_latest',
  nodejs_26: 'nodejs_lts nodejs_latest', 'python_3.15': 'python_latest',
  dotnet_10: 'dotnet_lts', dotnet_11: 'dotnet_latest'
}
const { BEFORE, TARGET } = process.env
const files = BEFORE && !/^0+$/.test(BEFORE)
  ? execFileSync('git', ['diff', '--name-only', BEFORE, 'HEAD'], {encoding:'utf8'}).trim().split('\n')
  : ['ci/']
const images = []
for (const [family, versions] of Object.entries(families)) {
  for (const version of versions.split(' ')) {
    const path = family + '/' + version
    const pkg = ['installers', 'oses', 'games'].includes(family) ? family : 'yolks'
    const tag = pkg === 'yolks' ? family.replace('_debian','') + '_' + version : version
    const context = ['oses','games'].includes(pkg) ? path : family
    const tags = [tag, ...(aliases[tag]?.split(' ') ?? [])].map(t => pkg + ':' + t)
    if (pkg === 'oses') tags.push(...tags.map(t => t.replace('oses:', 'yolks:')))
    const recipe = readFileSync(path + '/Dockerfile','utf8')
    if (pkg !== 'installers' && !existsSync(context + '/entrypoint.sh')) throw Error(path)
    if (recipe.includes('ghcr.io/') !== (version === 'hytale')) throw Error('Review dependencies for ' + path)
    const changed = files.some(f => f.startsWith(path + '/') || f === context + '/entrypoint.sh' ||
      f === '.gitattributes' || f === 'ci/' || (process.env.GITHUB_EVENT_NAME === 'pull_request' &&
        (f.startsWith('ci/') || f.startsWith('.github/workflows/'))))
    if (TARGET ? TARGET.split(',').includes(path) : changed)
      images.push({ path, context, tags: tags.join(' '), platforms: pkg === 'games' ? 'linux/amd64' : 'linux/amd64,linux/arm64' })
  }
}
if (TARGET && TARGET.split(',').length !== images.length) throw Error('Unknown or duplicate image')
const includeChildren = process.argv.includes('--all') || process.env.VALIDATE_ONLY === 'true' ||
  process.env.GITHUB_EVENT_NAME === 'pull_request'
const base = includeChildren ? images : images.filter(i => i.path !== 'games/hytale')
const hytale = images.some(i => ['games/hytale','java/25'].includes(i.path))
console.log('matrix=' + JSON.stringify(base))
console.log('hytale=' + hytale)
