FROM gradle:9.9.4-jdk17@sha256:b1519855caf683f916cbcc89eabf01fd83ee711ab8a7dcbfd0104ffb605f9436 AS build
WORKDIR /app

# only the paths the old .dockerignore allowed
COPY --from=src src src
# wildcard, so a repo without tests still builds
COPY --from=src tes[t]s tests
COPY build.gradle .
RUN gradle jproRelease --warning-mode all

# Ubuntu with required packages
# https://www.jpro.one/docs/current/2.7/PREPARING_LINUX_FOR_JPRO
# jpro 2026 bundles JavaFX 27, which needs Java 25
FROM eclipse-temurin:25.0.5.1_2-jre-noble@sha256:e1f573688f5faf6da5726c0edc3a52bfd8b160f512532ba3aa5a37a79d5c9ffb

# prevent interactive prompt from debconf
RUN echo 'debconf debconf/frontend select Noninteractive' | debconf-set-selections \
&& apt-get update \
&& apt-get -y --no-install-recommends install xorg libasound2t64 libgtk-3-0t64 unzip \
&& rm -rf /var/lib/apt/lists/*

COPY --from=build /app/build/distributions/app-jpro.zip .
RUN unzip app-jpro.zip -d . && rm app-jpro.zip

CMD ["./app-jpro/bin/start.sh"]
EXPOSE 8080
