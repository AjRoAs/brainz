#!/bin/sh
# Packs ./brainz as .deb and .rpm. Run from the repository root.
set -eu
version=$(sed -n 's/^ *version: "\(.*\)"/\1/p' package.blood)
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT

root=$stage/deb
install -Dm755 brainz "$root/usr/bin/brainz"
install -Dm644 -t "$root/usr/share/doc/brainz" README.md README.es.md
install -Dm644 LICENSE "$root/usr/share/doc/brainz/copyright"
mkdir "$root/DEBIAN"
# glibc 2.36 is the first Debian or Ubuntu release that loads DT_RELR binaries.
cat > "$root/DEBIAN/control" <<EOF
Package: brainz
Version: $version
Architecture: amd64
Maintainer: AjRoAs <AjRoAs@users.noreply.github.com>
Depends: libc6 (>= 2.36)
Section: utils
Priority: optional
Homepage: https://ajroas.github.io/brainz/
Description: CPU, GPU, NPU, memory and task monitor for the terminal
 Hardware, cores, memory, GPU, NPU and tasks in one terminal view.
EOF
chmod 755 "$root" "$root/DEBIAN"
dpkg-deb --root-owner-group --build "$root" brainz-linux-x86_64.deb

rpmbuild -bb --target x86_64 --define "version $version" --define "source $PWD" --define "_topdir $stage/rpm" packaging/brainz.spec
cp "$stage"/rpm/RPMS/x86_64/*.rpm brainz-linux-x86_64.rpm
