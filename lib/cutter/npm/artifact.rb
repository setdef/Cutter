# frozen_string_literal: true

require_relative "package"
require_relative "tarball"
require_relative "unreadable"

module Cutter
  module Npm
    class Artifact
      def initialize(name, folder)
        @name = name
        @folder = folder
      end

      def to_s = "the artifact #{@name}"

      def packages(prefix)
        link = @folder.symlink
        raise Unreadable, "#{self} holds a symbolic link, #{link}; upload the file itself" if link

        distinct(under(prefix).map { Package.new(Tarball.new(@folder.path_of(it))) })
      end

      private

      def files = @folder.paths.grep(/\.tgz\z/)

      def under(prefix)
        # A run for a tag may upload the one package it releases with no
        # folder, as release.yml takes its files.
        own = files.select { it.start_with?(prefix) }
        own.empty? ? files.reject { it.include?("/") } : own
      end

      def distinct(packages)
        # The build for each platform may write the same main package.
        packages.uniq { [it.name, it.integrity] }.group_by(&:name).map do |name, same|
          raise Unreadable, "#{self} holds #{name} more than once, with different files" if same.size > 1

          same.fetch(0)
        end
      end
    end
  end
end
