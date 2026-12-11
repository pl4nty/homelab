variable "SRC" {
  # renovate: branch=main
  default = "https://github.com/microsoft/MHA.git#ce15f1bcb10039b92815d8874bf2568d4046f309"
}

target "default" {
  contexts = {
    src = SRC
  }
  args = {
    # webpack.config.js needs the commit SHA, and the git context has no .git dir
    SCM_COMMIT_ID = element(split("#", SRC), 1)
  }
}
