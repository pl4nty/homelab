variable "MOLLY" {
  # renovate: tag=v8.37.3-2 versioning=regex:^v(?<major>\d+)\.(?<minor>\d+)\.(?<patch>\d+)(-(?<build>\d+))?$
  default = "https://github.com/mollyim/mollyim-android.git#9b9e63b194abe07bd74bc6dcedda6e90f4512146"
}

# upstream's Dockerfile up to its SDK, NDK and Gradle wrapper
target "toolchain" {
  context   = MOLLY
  target    = "toolchain"
  platforms = ["linux/amd64"]
}

target "default" {
  platforms = ["linux/amd64"]
  output    = ["type=image", "type=local,dest=dist,platform-split=false"]
  # mode=max would export the Gradle build tree, which a new Molly tag misses anyway
  cache-to = CACHE_TO ? ["type=registry,ref=ghcr.io/pl4nty/${APP}:buildcache,mode=min,ignore-error=true"] : []
  contexts = {
    src       = MOLLY
    toolchain = "target:toolchain"
  }
  secret = [
    "type=env,id=ANDROID_KEYSTORE",
    "type=env,id=ANDROID_KEYSTORE_PASSWORD",
    "type=env,id=ANDROID_KEY_ALIAS",
  ]
}
