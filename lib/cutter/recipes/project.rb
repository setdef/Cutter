# frozen_string_literal: true

module Cutter
  module Recipes
    class Project
      # GitHub gives the GNU licenses under names that SPDX has retired, since
      # it can't tell whether a project also allows their later versions.
      UNCLEAR = /\A(?:NOASSERTION|[AL]?GPL-[\d.]+|GFDL-[\d.]+)?\z/

      def initialize(repository)
        # What GitHub says of a repository.
        @repository = repository
      end

      def name = @repository.fetch("full_name")

      def page = "https://github.com/#{name}"

      def folder_of(tag) = "#{page}/releases/download/#{tag.to_s.gsub('/', '%2F')}"

      def description = @repository["description"].to_s.split.join(" ")

      def license
        stated = (@repository["license"] || {})["spdx_id"].to_s
        stated unless UNCLEAR.match?(stated)
      end
    end
  end
end
