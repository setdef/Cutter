# frozen_string_literal: true

D = Steep::Diagnostic

target :lib do
  signature "sig"
  check "lib", "tasks"
  library "digest", "fileutils", "json", "open3", "prism", "tmpdir"
  configure_code_diagnostics(D::Ruby.strict)
end
