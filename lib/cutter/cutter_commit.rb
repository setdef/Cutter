# frozen_string_literal: true

module Cutter
  class CutterCommit
    # A version: three numbers, and the hyphen and the rest of a prerelease
    # part, if any, such as `2.0.0-beta.1`.
    VERSION_TEXT = /\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?/
    # A tag: a package's has its tag prefix before the `v`.
    TAG = %r{[\w.@/-]*v#{VERSION_TEXT}}
    # The subject of the commit with which Cutter copies a release's section
    # to trunk's changelog: of a project's tag, or of a package's, whose tag
    # prefix comes before the `v`. An earlier Cutter dated every section so.
    RECORD = /\Achore: record (?<tag>#{TAG}) in the changelog\z/
    # The subject of the commit with which an earlier Cutter wrote the
    # versions it released into a project's version files: one tag, or the
    # tags of several packages, each after a comma and a space.
    VERSION = /\Achore: write (?<tags>#{TAG}(?:, #{TAG})*) into the version files\z/

    # The subject of the commit that Cutter releases: the tag of each project
    # that it is for.
    RELEASE = /\Achore: release (?<tags>#{TAG}(?:, #{TAG})*)\z/

    def self.release(tags) = new("chore: release #{tags.join(', ')}")

    def self.record(tag) = new("chore: record #{tag} in the changelog")

    def initialize(subject)
      @subject = subject
    end

    def to_s = @subject

    def refusal
      case @subject
      when RELEASE then "it is the commit that Cutter released"
      when RECORD then "it is the commit that records a release in the changelog"
      when VERSION
        "it is the commit that writes a version into the version files, and a person puts the cause " \
        "right, in the version-files declarations or in what the version broke"
      end
    end

    def released_tags = RELEASE.match(@subject)&.[](:tags)&.split(", ")

    def dated_tags = released_tags || [RECORD.match(@subject)&.[](:tag)].compact
  end
end
