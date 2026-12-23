#!/bin/sh
set -eu

cd "$(dirname "$0")"
. ./latest-alpha.sh

tarball=$(latest_alpha_tarball)
exec npm publish "./$tarball" --tag alpha --access public --registry https://registry.npmjs.org
