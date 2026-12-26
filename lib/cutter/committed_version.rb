# frozen_string_literal: true

require_relative "cutter_commit"
require_relative "stated_file"

module Cutter
  class CommittedVersion
    def self.of(commit, project)
      tags = CutterCommit.new(commit.subject).written_tags.to_a.map { project.tag(it) }
      tags.filter_map(&:version).first&.then { new(it, commit.parent) }
    end

    def initialize(version, parent)
      @version = version
      @parent = parent
    end

    # @dynamic version
    attr_reader :version

    def in?(stated, repository)
      file = stated.file
      return false unless file && stated.reading == @version

      # The commit writes only the files that lack the version, so one that
      # stated it before was raised by a person.
      !StatedFile.new(file, repository.file(file.path, @parent)).states?(@version)
    end
  end
end
