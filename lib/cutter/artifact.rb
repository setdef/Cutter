# frozen_string_literal: true

module Cutter
  class Artifact
    CHECKSUMS = "SHA256SUMS"

    def initialize(name, folder, github)
      @name = name
      @folder = folder
      @github = github
    end

    def problem
      # A link is checked before File.file? follows it.
      return symlink_problem if symlink

      return missing_problem if paths.empty?

      checksums_problem || duplicate_problem
    end

    def assets = paths.to_h { |path| [File.basename(path), File.join(@folder, path)] }.sort.to_h

    private

    def entries = @entries ||= Dir.glob("**/*", File::FNM_DOTMATCH, base: @folder).sort

    def paths = @paths ||= entries.select { |path| File.file?(File.join(@folder, path)) }

    def symlink = entries.find { |path| File.symlink?(File.join(@folder, path)) }

    def symlink_problem
      "the artifact #{@name} holds a symbolic link, #{symlink}; upload the file itself"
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

    def duplicate_problem
      name, same = paths.group_by { |path| File.basename(path) }.find { |_, group| group.size > 1 }
      return unless same

      "the artifact #{@name} holds two or more files named #{name}: #{same.join(', ')}; " \
        "give each file a name of its own"
    end
  end
end
