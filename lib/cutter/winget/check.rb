# frozen_string_literal: true

require "open3"
require "tmpdir"
require_relative "unready"

module Cutter
  module WinGet
    class Check
      # WinGet ends with 0x8A150028 for manifests that Microsoft takes and
      # WinGet warns about. A system may give a program's lowest 8 bits alone.
      WARNED = 0x28

      def self.write(folder, files) = files.each { |name, text| File.binwrite(File.join(folder, name), text) }

      def self.passed?(status) = status.success? || (status.exitstatus.to_i & 0xFF) == WARNED

      ABSENT = "WinGet, which checks the manifests, could not be downloaded"

      def initialize(program, log)
        @program = program
        @log = log
      end

      def pass(files)
        out, status = validate(files)
        return if Check.passed?(status)

        raise Unready, "winget validate refused the manifests: #{out.scrub.split.join(' ')[0, 300]}"
      rescue Errno::ENOENT
        raise Unready, ABSENT
      end

      private

      def validate(files)
        @log.puts "Cutter: winget validate"
        Dir.mktmpdir do |folder|
          Check.write(folder, files)
          Open3.capture2e(*@program, "validate", "--manifest", folder, "--disable-interactivity")
        end
      end
    end
  end
end
