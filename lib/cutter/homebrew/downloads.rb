# frozen_string_literal: true

module Cutter
  module Homebrew
    class Downloads
      def initialize(page, release, archives)
        # GitHub writes the slash in a package's tag so in an address.
        @folder = "#{page}/releases/download/#{release.tag.to_s.gsub('/', '%2F')}"
        @release = release
        @archives = archives
      end

      def first = lines(@archives.first)

      def others(system)
        # The formula starts with the first archive, outside any block.
        @archives.on(system).except(@archives.first).to_h { |platform, processor| [processor, lines(platform)] }
      end

      private

      def lines(platform)
        file = @archives.file(platform)
        [%(url "#{@folder}/#{file}"), %(sha256 "#{@release.digest(file)}")]
      end
    end
  end
end
