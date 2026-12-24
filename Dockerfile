FROM debian:bookworm

ARG ouch_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG OUCH_RELEASE

RUN mkdir -p /output/usr/bin \
    /output/usr/share/doc/ouch \
    /output/usr/share/man/man1 \
    /output/usr/share/bash-completion/completions \
    /output/usr/share/fish/vendor_completions.d \
    /output/usr/share/zsh/vendor-completions \
    /output/DEBIAN

COPY ${OUCH_RELEASE}/ouch /output/usr/bin/
COPY ${OUCH_RELEASE}/man/*.1 /output/usr/share/man/man1/
COPY ${OUCH_RELEASE}/completions/ouch.bash /output/usr/share/bash-completion/completions/ouch
COPY ${OUCH_RELEASE}/completions/ouch.fish /output/usr/share/fish/vendor_completions.d/
COPY ${OUCH_RELEASE}/completions/_ouch /output/usr/share/zsh/vendor-completions/
COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst /output/DEBIAN/postinst
COPY output/copyright /output/usr/share/doc/ouch/
COPY output/changelog.Debian /output/usr/share/doc/ouch/
COPY output/README.md /output/usr/share/doc/ouch/

RUN sed -i "s/FULL_VERSION/${FULL_VERSION%_*}/" /output/usr/share/doc/ouch/changelog.Debian \
 && gzip -9n /output/usr/share/man/man1/*.1 /output/usr/share/doc/ouch/changelog.Debian
RUN sed -i "s/ouch_VERSION/$ouch_VERSION/" /output/DEBIAN/control \
 && sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control \
 && sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control

# Host umask leaks through COPY (trap 33): normalise the modes.
RUN chmod 755 /output/usr/bin/ouch /output/DEBIAN/postinst \
 && find /output/usr/share -type f -exec chmod 644 {} + \
 && find /output -type d -exec chmod 755 {} + \
 && chmod 644 /output/DEBIAN/control

RUN dpkg-deb --root-owner-group -Zxz --build /output /ouch_${FULL_VERSION}.deb
