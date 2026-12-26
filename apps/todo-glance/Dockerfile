FROM gradle:9.9.4-jdk17@sha256:b1519855caf683f916cbcc89eabf01fd83ee711ab8a7dcbfd0104ffb605f9436 AS build
WORKDIR /app
ENV ANDROID_HOME=/opt/android
# accepts the SDK license, so Gradle downloads the SDK packages itself
RUN mkdir -p $ANDROID_HOME/licenses && echo 24333f8a63b6825ea9c5514f83c2829b004d1fee > $ANDROID_HOME/licenses/android-sdk-license
COPY . .
RUN --mount=type=cache,target=/home/gradle/.gradle/caches gradle assembleRelease lintRelease --no-daemon --warning-mode all

FROM scratch
COPY --from=build /app/app/build/outputs/apk/release/*.apk /
