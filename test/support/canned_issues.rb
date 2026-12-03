# frozen_string_literal: true

module CannedIssues
  # GitHub's answers for a repository with no open issue of Cutter's, which
  # files issue 3.
  ISSUES = "/repos/acme/invoice/issues"
  FILED = "POST #{ISSUES}".freeze

  def self.answer(stand_in)
    stand_in.on("GET #{ISSUES}?state=open&labels=cutter&per_page=100", [])
    stand_in.on(FILED, { number: 3, html_url: "https://github.com/acme/invoice/issues/3" }, 201)
  end
end
