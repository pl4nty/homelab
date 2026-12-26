# Molly (https://github.com/mollyim/mollyim-android) with one-time-pad.patch, built like upstream's reproducible-builds
# - prodStore: the website flavour's updater would offer upstream Molly, which a different signing key can't install over
# - signed when the environment has ANDROID_KEYSTORE (base64 JKS), ANDROID_KEYSTORE_PASSWORD and ANDROID_KEY_ALIAS
# download the APK from the latest molly-otp/sha-* release
FROM toolchain AS build
WORKDIR /molly
COPY --from=src . .
COPY *.patch /tmp/
RUN git apply /tmp/*.patch
RUN --mount=type=secret,id=ANDROID_KEYSTORE \
  --mount=type=secret,id=ANDROID_KEYSTORE_PASSWORD,env=CI_KEYSTORE_PASSWORD \
  --mount=type=secret,id=ANDROID_KEY_ALIAS,env=CI_KEYSTORE_ALIAS \
  --mount=type=tmpfs,target=/certs \
  if [ -s /run/secrets/ANDROID_KEYSTORE ]; then \
    base64 -d /run/secrets/ANDROID_KEYSTORE > /certs/keystore.jks && export CI_KEYSTORE_PATH=/certs/keystore.jks; \
  fi && ./gradlew -PCI=true :app:assembleProdStoreRelease

FROM scratch
COPY --from=build /molly/app/build/outputs/apk/prodStore/release/*.apk /
