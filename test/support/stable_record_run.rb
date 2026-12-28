# frozen_string_literal: true

require "support/bare_trunk"
require "support/github_stand_in"
require "support/invoice_changelog"
require "support/record_run"
require "support/stable_record_kind"

StableRecordRun = Data.define(:status, :out, :err, :summary, :requests)

class StableRecordRun
  MASK = /^::add-mask::.*\n/
  # A run gives the same result each time, so each kind of run happens once
  # for all the tests that read it.
  RUNS = Hash.new { |runs, kind| runs[kind] = GitHubStandIn.open { run(kind, it) } }

  def self.of(app:, differing:) = RUNS[StableRecordKind.new(app, differing)]

  def self.run(kind, stand_in)
    kind.answer(stand_in)
    BareTrunk.open("CHANGELOG.md" => InvoiceChangelog::TAGGED) do |trunk|
      locations = { "GITHUB_API_URL" => stand_in.url, "GITHUB_SERVER_URL" => trunk.server_url }
      new(*RecordRun.execute(kind.input, locations.merge(kind.variables)), stand_in.requests)
    end
  end

  def lines = requests.map(&:line)

  def moves = requests.select { it.verb == "PATCH" }.map { it.headers["authorization"] }

  def masks = out.scan(MASK).map(&:chomp)

  def warnings = out.scan(/^::warning::.*$/)

  def shown = [out.gsub(MASK, ""), err, summary].join

  def moved = [status, moves]
end
