# frozen_string_literal: true

require "support/bare_trunk"
require "support/canned_release"
require "support/github_stand_in"
require "support/patch_record_answers"
require "support/patch_scenario"
require "support/record_run"
require "support/recorded_branches"

class PatchRecorder
  def initialize(scenario)
    @scenario = scenario
  end

  def perform = GitHubStandIn.open { answered(it) }

  private

  def answered(stand_in)
    answer(stand_in)
    BareTrunk.open(@scenario.changelog => PatchChangelog::TRUNK) { observed(stand_in, it) }
  end

  def answer(stand_in)
    CannedRelease.new(stand_in).tags_and_changelogs(@scenario.repository::HELD)
    PatchRecordAnswers.for(@scenario).each { |line, (body, status)| stand_in.on(line, body, status) }
  end

  def observed(stand_in, server)
    server.push_to(@scenario.branch, @scenario.changelog => PatchChangelog::TAGGED)
    status = execute(stand_in, server)
    seen = RecordedBranches.new(server, @scenario)
    PatchRecordRun.new(status, stand_in.requests, seen.changelogs, seen.versions, seen.latest)
  end

  def execute(stand_in, server)
    locations = { "GITHUB_API_URL" => stand_in.url, "GITHUB_SERVER_URL" => server.server_url }
    # The record-command writes the version where a commit can be seen to carry it.
    command = { "CUTTER_RECORD_COMMAND" => 'printf "%s\n" "$CUTTER_VERSION" > VERSION' }
    RecordRun.execute("secret-token", locations.merge(@scenario.variables, command)).first
  end
end
