# frozen_string_literal: true

require "support/carry_answers"
require "support/carry_run"

class CutCarry
  # Moves the release of a CarryRun to a version commit that no branch holds,
  # on the commit that trunk's run tested, and has trunk go on from there.
  SUBJECT = "chore: write v1.1.0 into the version files"
  FILES = { "lib/invoice/version.rb" => %(VERSION = "1.1.0"\n) }.freeze

  def self.result
    # A run gives the same result each time, so it happens once.
    @result ||= GitHubStandIn.open { CarryRun.carried(it, new) }
  end

  def initialize
    @comparison = {}
  end

  def place(trunk, server, tested)
    cut = server.move_beside("v1.1.0", FILES, SUBJECT)
    trunk.push({ "README.md" => "# Invoice\n" }, "docs: say what an invoice is")
    compare(cut, tested)
    cut
  end

  def tell(stand_in) = @comparison.each { |cut, answer| stand_in.on(CutCarry.request(cut), answer) }

  def self.request(cut) = "GET #{CarryAnswers::REPO}/compare/#{cut}...trunk?per_page=1"

  private

  def compare(cut, tested)
    base = { sha: cut, commit: { message: SUBJECT }, parents: [{ sha: tested }] }
    @comparison[cut] = { status: "diverged", base_commit: base, merge_base_commit: { sha: tested } }
  end
end
