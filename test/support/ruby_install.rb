# frozen_string_literal: true

require "fileutils"
require "open3"
require "tmpdir"
require "support/curl_request"
require "support/ruby_archive"

# What a run of exe/install-ruby did: its exit status and output, the lines it
# added to the job's PATH with ROOT for the folder of the run, what it
# asked curl for, and whether it unpacked the archive.
RubyInstall = Data.define(:status, :output, :path, :request, :unpacked)

class RubyInstall
  SCRIPTS = %w[install-ruby install-pinned download-pinned]
            .to_h { ["cutter/exe/#{it}", File.expand_path("../../exe/#{it}", __dir__)] }
  # Stands in for curl, so that no test reaches the network. It keeps the
  # arguments it gets, and copies the archive to the path after --output.
  CURL = <<~SH
    #!/bin/sh
    printf '%s\\n' "$@" > asked
    while [ "$1" != --output ]; do shift; done
    cp archive "$2"
  SH

  def self.of(pins, archive = RubyArchive::BYTES, **variables)
    Dir.mktmpdir { |root| Execution.new(root, pins.to_s, archive).result(variables.transform_keys(&:to_s)) }
  end

  def outcome = [status, path, unpacked]

  class Execution
    def initialize(root, pins, archive)
      @root = root
      { "cutter/mise.toml" => pins, **SCRIPTS.transform_values { File.binread(it) }, "bin/curl" => CURL,
        "temp/archive" => archive, "temp/asked" => "", "path" => "" }.each { |name, text| write(name, text) }
    end

    def result(runner)
      output, status = Open3.capture2e(variables.merge(runner), "bash", path("cutter/exe/install-ruby"))
      RubyInstall.new(status: status.exitstatus, output:, path: read("path").gsub(@root, "ROOT"), request:,
                      unpacked: File.exist?(path("temp/cutter-ruby")))
    end

    private

    def request = CurlRequest.new(read("temp/asked").split("\n"))

    def variables
      { "RUNNER_TEMP" => path("temp"), "GITHUB_PATH" => path("path"),
        "PATH" => [path("bin"), ENV.fetch("PATH")].join(File::PATH_SEPARATOR) }
    end

    def path(name) = File.join(@root, name)

    def read(name) = File.read(path(name))

    def write(name, bytes)
      file = path(name)
      FileUtils.mkdir_p(File.dirname(file))
      File.write(file, bytes, mode: "wb", perm: 0o755)
    end
  end
end
