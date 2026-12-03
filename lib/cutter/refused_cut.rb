# frozen_string_literal: true

require_relative "failed_cut"
require_relative "github/error"
require_relative "line_exists"

module Cutter
  class RefusedCut
    def initialize(line, github, error)
      @line = line
      @github = github
      @error = error
    end

    def outcome
      # A person may have cut the branch between the check and the cut, which
      # begins the line as well as Cutter's cut does. A line is cut only in
      # the run that publishes the version that begins it, so a cut that
      # failed with the branch missing is never tried again.
      present? ? LineExists.new(@line) : FailedCut.new(@line, @error.to_s)
    end

    private

    def present?
      @github.branch(@line.branch).commit
    rescue GitHub::Error
      # GitHub can't say whether the branch exists, so the cut counts as failed.
      nil
    end
  end
end
