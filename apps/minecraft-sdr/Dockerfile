FROM steamcmd/steamcmd:ubuntu-24@sha256:ea1d67595184a2dbf0ca30b020744d73357ae7abaae69165ad52b4f8e426a732 AS steamclient
# app 1007 is the Steamworks SDK redistributable, which has the steamclient.so game servers load
RUN steamcmd +force_install_dir /redist +login anonymous +app_update 1007 validate +quit

FROM gradle:9.9.3-jdk25@sha256:eac075c62b05b8129307dace8bdfd5da4e7c9c87ef0fc896324ef1608bab8742 AS build
WORKDIR /app
COPY . .
COPY --from=sdk redistributable_bin/linux64/libsteam_api.so redistributable_bin/win64/steam_api64.dll redistributable_bin/osx/libsteam_api.dylib bridge/src/main/resources/natives/
RUN --mount=type=cache,target=/home/gradle/.gradle/caches gradle build --no-daemon --warning-mode all

FROM eclipse-temurin:25.0.5.1_2-jre-noble@sha256:22979b66470fe2b26bfe2716793388ddcc131cc6965772f1d0383c8154138fdd
WORKDIR /app
COPY --from=steamclient /redist/linux64/steamclient.so steam/
COPY --from=build /app/bridge/build/libs/bridge-*.jar minecraft-sdr.jar
COPY --from=build /app/fabric/build/libs/minecraft-sdr-fabric-*[0-9].jar public/minecraft-sdr-fabric.jar
COPY --from=build /app/bridge/build/libs/bridge-*.jar public/minecraft-sdr.jar
ENV LD_LIBRARY_PATH=/app/steam
USER 1000
ENTRYPOINT ["java", "-jar", "/app/minecraft-sdr.jar"]
CMD ["serve", "minecraft:25565", "8080", "/app/public"]
EXPOSE 8080
