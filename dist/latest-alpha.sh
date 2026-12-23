#!/bin/sh

# Sourced by the npm release scripts after they enter the dist directory.
latest_alpha_tarball() {
    node <<'NODE'
const { readdirSync } = require('node:fs');
const pattern = /^ethmcc-lxts-(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)-alpha\.(0|[1-9]\d*)\.tgz$/;
const releases = readdirSync('.', { withFileTypes: true })
    .filter(entry => entry.isFile())
    .map(entry => pattern.exec(entry.name))
    .filter(Boolean);

releases.sort((a, b) => {
    for (let index = 1; index < a.length; index++) {
        const left = BigInt(a[index]);
        const right = BigInt(b[index]);
        if (left !== right) return left > right ? -1 : 1;
    }
    return 0;
});

if (releases.length === 0) {
    console.error('No @ethmcc/lxts alpha tarballs found in dist.');
    process.exit(1);
}
console.log(releases[0][0]);
NODE
}
