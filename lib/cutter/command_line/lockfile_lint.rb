# frozen_string_literal: true

require_relative "../checkout_file"
require_relative "../gem_place"
require_relative "../path_gems"
require_relative "disk_file"

module Cutter
  module CommandLine
    class LockfileLint
      def initialize(root, repository)
        @root = root
        @repository = repository
        @lockfiles = nil
      end

      def messages(declared, files)
        declared.map(&:path).uniq.flat_map do |path|
          gem = GemPlace.of(path)
          gem ? left_out(files, path, gem) : []
        end
      end

      private

      def left_out(files, path, gem)
        lockfiles.filter_map do |lockfile, text|
          section = PathGems.new(lockfile, text).section(gem)
          message(path, lockfile, gem.name) if section && files.none? { it.path == lockfile && it.stated(section) }
        end
      end

      def message(path, lockfile, name)
        "version-files lists #{path} and not #{lockfile}, which states #{name}'s version, so Bundler refuses to " \
          "install from it once Cutter raises the version; add path: #{lockfile} with kind: Gemfile.lock and " \
          "name: #{name}"
      end

      def lockfiles = @lockfiles ||= tracked.filter_map { |path| read(path) }.to_h

      def tracked
        @repository.files.select { it.valid_encoding? && File.basename(it) == GemPlace::LOCKFILE }
      end

      def read(path)
        place = CheckoutFile.new(@root, path).place
        [path, DiskFile.new(place, path).text] if place
      end
    end
  end
end
