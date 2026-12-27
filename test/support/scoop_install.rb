# frozen_string_literal: true

require "fileutils"
require "open3"
require "tmpdir"
require "support/ruby_archive"
require "support/ruby_install"

module ScoopInstall
  SCRIPTS = %w[install-scoop download-pinned]
            .to_h { ["cutter/exe/#{it}", File.expand_path("../../exe/#{it}", __dir__)] }
  KEYS = %w[scoop-schema scoop-json scoop-json-schema scoop-validator].freeze

  def self.of(digest)
    Dir.mktmpdir do |root|
      lay_out(root, digest)
      [status(root), Dir.glob("**/*.{dll,json}", base: File.join(root, "temp", "cutter-scoop")).sort]
    end
  end

  def self.lay_out(root, digest)
    files(digest).each do |name, bytes|
      file = File.join(root, name)
      FileUtils.mkdir_p(File.dirname(file))
      File.write(file, bytes, mode: "wb", perm: 0o755)
    end
  end

  def self.files(digest)
    pins = KEYS.map { "#{it} = { url = \"https://example.com/#{it}\", checksum = \"sha256:#{digest}\" }\n" }
    { "cutter/mise.toml" => pins.join, "bin/curl" => RubyInstall::CURL, "temp/archive" => RubyArchive::BYTES,
      "temp/asked" => "", **SCRIPTS.transform_values { File.binread(it) } }
  end

  def self.status(root)
    temp = File.join(root, "temp")
    variables = { "RUNNER_TEMP" => temp, "PATH" => [File.join(root, "bin"), ENV.fetch("PATH")].join(":") }
    Open3.capture2e(variables, "bash", File.join(root, "cutter/exe/install-scoop"), chdir: temp).last.exitstatus
  end
end
