FROM debian:bookworm

ARG TERRAGRUNT_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG TERRAGRUNT_RELEASE

RUN mkdir -p /output/usr/bin
RUN mkdir -p /output/usr/share/doc/terragrunt
RUN mkdir -p /output/usr/share/bash-completion/completions
RUN mkdir -p /output/DEBIAN

# Terragrunt has no self-updater; the binary goes straight into /usr/bin.
COPY ${TERRAGRUNT_RELEASE}/terragrunt /output/usr/bin/terragrunt

# Terragrunt completes itself (posener/complete): bash calls the binary with
# COMP_LINE set. This is the line `terragrunt --install-autocomplete` would
# append to ~/.bashrc, shipped system-wide instead.
RUN printf '%s\n' \
    '# bash completion for terragrunt: the binary answers completion requests itself.' \
    'complete -C /usr/bin/terragrunt terragrunt' \
    > /output/usr/share/bash-completion/completions/terragrunt

COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst /output/DEBIAN/postinst
COPY output/copyright /output/usr/share/doc/terragrunt/
COPY output/changelog.Debian /output/usr/share/doc/terragrunt/
COPY output/README.md /output/usr/share/doc/terragrunt/

# COPY keeps the host's file modes; normalise them (a 002 umask would leave
# group-writable files), then restore the executables.
RUN chmod -R u=rwX,go=rX /output \
 && chmod 755 /output/usr/bin/terragrunt /output/DEBIAN/postinst

RUN sed -i "s/FULL_VERSION/$FULL_VERSION/" /output/usr/share/doc/terragrunt/changelog.Debian
RUN sed -i "s/TERRAGRUNT_VERSION/$TERRAGRUNT_VERSION/" /output/DEBIAN/control
RUN sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control
RUN sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control

RUN dpkg-deb -Zxz --build /output /terragrunt_${FULL_VERSION}.deb
