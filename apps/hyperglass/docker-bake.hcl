target "default" {
  # upstream only publishes amd64, and it runs on the Oracle arm64 node
  platforms = ["linux/arm64"]
  # v3.0.0. No renovate comment, because it only tracks branches
  context = "https://github.com/hyperglass-community/hyperglass.git#4f32d16e0e1f3c2546eeb1707ce123cb6e171e33"
}
