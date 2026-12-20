variable "SRC" {
  # renovate: branch=main
  default = "https://github.com/microsoft/MHA.git#22efa63ac24513fb7bb83f74c116822a07f24048"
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
