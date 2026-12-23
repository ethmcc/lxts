#!/bin/sh
set -eu

cd "$(dirname "$0")"
. ./latest-alpha.sh

tarball=$(latest_alpha_tarball)
version=${tarball#ethmcc-lxts-}
version=${version%.tgz}
exec npm dist-tag add "@ethmcc/lxts@$version" latest --registry https://registry.npmjs.org
