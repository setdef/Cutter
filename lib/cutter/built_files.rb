# frozen_string_literal: true

require_relative "unpublishable"

module Cutter
  class BuiltFiles
    def initialize(name, folder, ending)
      @name = name
      @folder = folder
      @ending = ending
    end

    def to_s = "the artifact #{@name}"

    def of(prefix)
      link = @folder.symlink
      raise Unpublishable, "#{self} holds a symbolic link, #{link}; upload the file itself" if link

      distinct(under(prefix).map { yield @folder.path_of(it) })
    end

    private

    def files = @folder.paths.select { it.end_with?(@ending) }

    def under(prefix)
      # A run for a tag may upload the one package it releases with no
      # folder, as release.yml takes its files.
      own = files.select { it.start_with?(prefix) }
      own.empty? ? files.reject { it.include?("/") } : own
    end

    def distinct(built)
      # Two jobs of a build may write the same file, such as npm's main
      # package.
      built.uniq { [it.name, it.integrity] }.group_by(&:name).map do |name, same|
        raise Unpublishable, "#{self} holds #{name} more than once, with different files" if same.size > 1

        same.fetch(0)
      end
    end
  end
end
