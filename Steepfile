# frozen_string_literal: true

D = Steep::Diagnostic

target :lib do
  signature "sig"
  check "lib", "tasks"
  library "date", "digest", "fileutils", "json", "net-http", "open3", "openssl", "prism", "psych", "shellwords",
          "socket", "time", "tmpdir", "uri"
  configure_code_diagnostics(D::Ruby.strict)
end
