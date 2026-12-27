# frozen_string_literal: true

module Cutter
  module Homebrew
    class Downloads
      def initialize(project, release, archives)
        @folder = project.folder_of(release.tag)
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
