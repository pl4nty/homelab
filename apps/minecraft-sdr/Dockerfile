FROM steamcmd/steamcmd:ubuntu-24@sha256:3d98cb86e40663afe368258b340af3ea3d30eaab3336feb5f6f9b4ec59d2d2f2 AS steamclient
# app 1007 is the Steamworks SDK redistributable, which has the steamclient.so game servers load
RUN steamcmd +force_install_dir /redist +login anonymous +app_update 1007 validate +quit

FROM gradle:9.9.3-jdk25@sha256:eac075c62b05b8129307dace8bdfd5da4e7c9c87ef0fc896324ef1608bab8742 AS build
WORKDIR /app
COPY . .
COPY --from=sdk redistributable_bin/linux64/libsteam_api.so redistributable_bin/win64/steam_api64.dll redistributable_bin/osx/libsteam_api.dylib bridge/src/main/resources/natives/
RUN --mount=type=cache,target=/home/gradle/.gradle/caches gradle build --no-daemon --warning-mode all

FROM eclipse-temurin:25.0.5.1_2-jre-noble@sha256:4d4dcd22a86e89648ddee73ca484ae307df38d26c33a7475fe0b0458d2da2c0e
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
