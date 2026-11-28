# frozen_string_literal: true

D = Steep::Diagnostic

target :lib do
  signature "sig"
  check "lib", "tasks"
  library "digest", "fileutils", "json", "net-http", "open3", "prism", "shellwords", "socket", "tmpdir", "uri"
  configure_code_diagnostics(D::Ruby.strict)
end
