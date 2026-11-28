# frozen_string_literal: true

require "support/bare_trunk"
require "support/canned_release"
require "support/github_stand_in"
require "support/patch_repository"
require "support/record_run"

PatchRecordRun = Data.define(:status, :requests, :changelogs, :versions, :logs)

class PatchRecordRun
  BRANCHES = ["trunk", PatchRepository::BRANCH].freeze
  # The record step's variables for the run of v1.0.1, whose record-command
  # writes the version where the commit can be seen to carry it.
  VARIABLES = { "GITHUB_REF_NAME" => "v1.0.1",
                "CUTTER_RECORD_COMMAND" => 'printf "%s\n" "$CUTTER_VERSION" > VERSION' }.freeze
  # The answers GitHub gives besides the tags and the changelogs.
  ANSWERS = {
    "GET #{CannedRelease::REPO}/compare/#{PatchRepository::RELEASED}...#{PatchRepository::TAGGED}?per_page=1" =>
      [{ status: "ahead" }, 200],
    "GET #{CannedRelease::REPO}/compare/#{PatchRepository::TAGGED}...#{PatchRepository::BRANCH}?per_page=1" =>
      [{ status: "identical" }, 200],
    "GET #{CannedRelease::REPO}/releases/tags/v1.0.0" => [{ id: 3 }, 200],
    "POST #{CannedRelease::REPO}/actions/workflows/ci.yml/dispatches" => [{}, 204]
  }.freeze

  def self.run = @run ||= GitHubStandIn.open { answered(it) }

  def self.answered(stand_in)
    answer(stand_in)
    BareTrunk.open("CHANGELOG.md" => PatchChangelog::TRUNK) do |server|
      server.push_to(PatchRepository::BRANCH, { "CHANGELOG.md" => PatchChangelog::TAGGED })
      new(execute(stand_in, server), stand_in.requests, *%w[CHANGELOG.md VERSION].map { on_each(server, it) },
          latest(server))
    end
  end

  def self.execute(stand_in, server)
    locations = { "GITHUB_API_URL" => stand_in.url, "GITHUB_SERVER_URL" => server.server_url }
    RecordRun.execute("secret-token", locations.merge(VARIABLES)).first
  end

  def self.answer(stand_in)
    CannedRelease.new(stand_in).tags_and_changelogs(PatchRepository::HELD)
    ANSWERS.each { |line, (body, status)| stand_in.on(line, body, status) }
  end

  def self.on_each(server, path) = BRANCHES.to_h { [it, server.file(path, it)] }

  def self.latest(server) = BRANCHES.to_h { [it, server.log(it).first] }

  def dispatched = requests.select { it.verb == "POST" }.map { it.json.fetch("ref") }
end
