# frozen_string_literal: true

require "support/canned_issues"
require "support/canned_release"

class CannedFiling < CannedRelease
  def answer
    # A repository with no open issue of Cutter's, which files issue 3.
    CannedIssues.answer(stand_in)
  end
end
