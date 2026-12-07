# frozen_string_literal: true

module Cutter
  class CutterCommit
    # The subject of the commit with which Cutter's release workflow records
    # a release in the changelog: of a project's tag, or of a package's,
    # whose tag prefix comes before the `v`.
    RECORD = %r{\Achore: record [\w.@/-]*v(?<version>\d+\.\d+\.\d+) in the changelog\z}

    def self.record(tag) = new("chore: record #{tag} in the changelog")

    def initialize(subject)
      @subject = subject
    end

    def to_s = @subject

    def refusal
      case @subject
      when RECORD then "it is the commit that records a release in the changelog"
      end
    end

    def recorded_version = RECORD.match(@subject)&.[](:version)
  end
end
