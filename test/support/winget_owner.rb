# frozen_string_literal: true

require "fileutils"
require "json"
require "tmpdir"
require "support/fake_gh"
require "support/github_stand_in"

class WinGetOwner
  # What gh is asked of the job's secret.
  HELD = "secret list --repo acme/invoice --env winget --json name"
  SET = "secret set WINGET_TOKEN --repo acme/invoice --env winget"

  attr_reader :github, :hub

  def initialize
    # What GitHub has of the project acme/invoice, and of the account acme-bot,
    # whose token has the one scope that a request needs.
    @folder = Dir.mktmpdir
    @github = GitHubStandIn.new.start
    @hub = FakeGh.new(@folder).reach(@github.url)
    allows("push" => false)
    knows("acme-bot", "public_repo")
    forked(200)
    hub.say(HELD, "[]")
  end

  def allows(permissions)
    github.on("GET /repos/acme/invoice", { "full_name" => "acme/invoice", "permissions" => permissions })
  end

  def knows(login, scopes)
    github.give("GET /user", GitHubStandIn::Answer.new(200, JSON.generate({ "login" => login }),
                                                       { "x-oauth-scopes" => scopes }))
  end

  def forked(status) = github.on("GET /repos/acme-bot/winget-pkgs", {}, status)

  def places = { github: github.url, program: hub.program }

  def leave
    github.stop
    FileUtils.rm_r(@folder)
  end
end
