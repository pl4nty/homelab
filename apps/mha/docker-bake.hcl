variable "SRC" {
  # renovate: branch=main
  default = "https://github.com/microsoft/MHA.git#d6beeed2138ce81a9d4d139db8fb3bfc341b9a06"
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
