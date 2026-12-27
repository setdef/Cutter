# frozen_string_literal: true

D = Steep::Diagnostic

target :lib do
  signature "sig"
  check "lib", "tasks"
  library "date", "did_you_mean", "digest", "fileutils", "json", "net-http", "open3", "openssl", "optparse", "prism",
          "psych", "ripper", "shellwords", "socket", "time", "tmpdir", "uri", "zlib"
  configure_code_diagnostics(D::Ruby.strict)
end
