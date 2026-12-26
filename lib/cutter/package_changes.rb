# frozen_string_literal: true

require_relative "package_folder"

module Cutter
  class PackageChanges
    def initialize(packages, project)
      @folders = packages.to_a.map { PackageFolder.new(it) }
      @prefix = project.line_prefix
    end

    def in?(files) = files.at_limit? || files.paths.any? { owners(it).include?(@prefix) }

    private

    def owners(path)
      # A file goes with the innermost package around it. One outside every
      # package's folder may be any package's, and a release held back by
      # mistake comes out with the next run, where one made by mistake stays.
      depths = @folders.to_h { [it.prefix, it.depth_of(path)] }
      innermost = depths.values.max
      depths.select { |_, depth| depth == innermost }.keys
    end
  end
end
