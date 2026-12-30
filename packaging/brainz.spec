# Built by CI around the finished binary: rpmbuild -bb --define "version x.y.z" --define "source $PWD"
%global debug_package %{nil}
%global __os_install_post %{nil}
%global _build_id_links none
Name: brainz
Version: %{version}
Release: 1
Summary: CPU, GPU, NPU, memory and task monitor for the terminal
License: MIT
URL: https://ajroas.github.io/brainz/

%description
Hardware, cores, memory, GPU, NPU and tasks in one terminal view.

%install
install -Dm755 %{source}/brainz %{buildroot}/usr/bin/brainz
install -Dm644 -t %{buildroot}/usr/share/doc/brainz %{source}/README.md %{source}/README.es.md %{source}/LICENSE

%files
/usr/bin/brainz
/usr/share/doc/brainz
