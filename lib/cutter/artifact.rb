# frozen_string_literal: true

require_relative "checksums"
require_relative "folder"

module Cutter
  class Artifact
    CHECKSUMS = "SHA256SUMS"

    def initialize(name, folder, github)
      @name = name
      @files = Folder.new(folder)
      @github = github
    end

    def problem = symlink_problem || (paths.empty? ? missing_problem : listing_problem)

    def assets = @files.assets

    private

    def paths = @files.paths

    def listing_problem = checksums_problem || duplicate_problem || unlistable_problem

    def symlink_problem
      link = @files.symlink
      "the artifact #{@name} holds a symbolic link, #{link}; upload the file itself" if link
    end

    def missing_problem
      # The download step fails for any reason, so only GitHub knows whether
      # this run uploaded the artifact.
      return "this run uploaded no artifact named #{@name}" unless @github.artifact_uploaded?(@name)

      "the artifact #{@name} could not be downloaded from this run; run the release job again"
    end

    def checksums_problem
      path = paths.find { |candidate| File.basename(candidate) == CHECKSUMS }
      "the artifact #{@name} holds #{path}; leave it out, since Cutter writes #{CHECKSUMS}" if path
    end

    def unlistable_problem
      name = Checksums.new(assets).unlistable
      "the artifact #{@name} holds a file whose name has a newline or a backslash: #{name.inspect}; rename it" if name
    end

    def duplicate_problem
      name, same = paths.group_by { |path| File.basename(path) }.find { |_, group| group.size > 1 }
      return unless same

      "the artifact #{@name} holds two or more files named #{name}: #{same.join(', ')}; " \
        "give each file a name of its own"
    end
  end
end
