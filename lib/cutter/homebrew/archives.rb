# frozen_string_literal: true

require_relative "../recipes/program_archives"

module Cutter
  module Homebrew
    class Archives
      # The archives that Homebrew installs a program from, by the end of
      # their names, with Homebrew's words for the system and the processor.
      # The first that a release has is the one a formula starts with.
      PLATFORMS = { "arm64-darwin" => %w[macos arm], "x86_64-darwin" => %w[macos intel],
                    "x86_64-linux" => %w[linux intel], "aarch64-linux" => %w[linux arm] }.freeze
      FORM = /\A(?<program>[A-Za-z][\w.+-]*?)-(?<platform>#{Regexp.union(PLATFORMS.keys)})\.tar\.gz\z/

      def self.of(release)
        Recipes::ProgramArchives.new(release, FORM).unversioned.group_by { it[:program].to_s }.map do |program, found|
          new(program, found.map { it[:platform].to_s })
        end
      end

      def initialize(program, platforms)
        @program = program
        @platforms = PLATFORMS.slice(*platforms)
      end

      # @dynamic program
      attr_reader :program

      def first = @platforms.keys.fetch(0)

      def file(platform) = "#{program}-#{platform}.tar.gz"

      def on(system) = @platforms.select { |_, words| words.first == system }.transform_values { it.fetch(1) }

      def sole_system
        systems = @platforms.values.map { it.fetch(0) }.uniq
        systems.fetch(0) if systems.one?
      end
    end
  end
end
