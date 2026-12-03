# frozen_string_literal: true

require "cutter/github/issue_tracker"
require "support/client_test_case"

class IssueTrackerTestCase < ClientTestCase
  LIST = "GET /repos/acme/invoice/issues?state=open&labels=cutter&per_page=100"
  MARKED = "<!-- cutter-issue build-cop+trunk -->\n\nWhat happened"
  BOT = { "login" => "github-actions[bot]" }.freeze

  def self.url(number) = "https://github.com/acme/invoice/issues/#{number}"

  def self.issue(number, body = MARKED, more = {})
    # As GitHub gives an issue that the run's token filed.
    { "number" => number, "html_url" => url(number), "body" => body, "user" => BOT, **more }
  end

  private

  def tracker = Cutter::GitHub::IssueTracker.new(connection, "acme/invoice")

  def url(...) = self.class.url(...)

  def issue(...) = self.class.issue(...)
end
