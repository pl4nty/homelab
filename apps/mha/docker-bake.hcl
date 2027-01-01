variable "SRC" {
  # renovate: branch=main
  default = "https://github.com/microsoft/MHA.git#bc6752f253b5f551724e2559d0ddfbdb68986839"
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
