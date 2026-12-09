variable "SRC" {
  # renovate: branch=main
  default = "https://github.com/microsoft/MHA.git#f1a9ea1c69ee4daa93b4f9a950158a466f04c9ab"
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
