# frozen_string_literal: true

module Cutter
  class CutterCommit
    # A version: three numbers, and the hyphen and the rest of a prerelease
    # part, if any, such as `2.0.0-beta.1`.
    VERSION_TEXT = /\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?/
    # The subject of the commit with which Cutter's release workflow records
    # a release in the changelog: of a project's tag, or of a package's,
    # whose tag prefix comes before the `v`.
    RECORD = %r{\Achore: record (?<tag>[\w.@/-]*v(?<version>#{VERSION_TEXT})) in the changelog\z}
    # A tag: a package's has its tag prefix before the `v`.
    TAG = %r{[\w.@/-]*v#{VERSION_TEXT}}
    # The subject of the commit with which Cutter's release workflow writes
    # the versions it releases into a project's version files: one tag, or
    # the tags of several packages, each after a comma and a space.
    VERSION = /\Achore: write (?<tags>#{TAG}(?:, #{TAG})*) into the version files\z/

    # The subject of the commit that Cutter releases: the tag of each project
    # that it is for.
    RELEASE = /\Achore: release (?<tags>#{TAG}(?:, #{TAG})*)\z/

    def self.release(tags) = new("chore: release #{tags.join(', ')}")

    def self.record(tag) = new("chore: record #{tag} in the changelog")

    def self.version(tags) = new("chore: write #{tags.join(', ')} into the version files")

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

    def recorded_version = RECORD.match(@subject)&.[](:version)

    def recorded_tag = RECORD.match(@subject)&.[](:tag)

    def tags = written_tags || [recorded_tag].compact

    def written_tags = VERSION.match(@subject)&.[](:tags)&.split(", ")
  end
end
