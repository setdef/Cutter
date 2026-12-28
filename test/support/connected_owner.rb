# frozen_string_literal: true

require "fileutils"
require "tmpdir"
require "support/bare_trunk"
require "support/fake_gh"
require "support/github_stand_in"
require "support/recipe_server"

class ConnectedOwner
  # What gh is asked of the deploy keys and the job's secret.
  KEYS = "repos/acme/homebrew-tap/keys"
  LIST = "api --method GET #{KEYS}?per_page=100".freeze
  ADD = "api --method POST #{KEYS} --input -".freeze
  SET = "secret set HOMEBREW_TAP_KEY --repo acme/invoice --env homebrew"
  HELD = "secret list --repo acme/invoice --env homebrew --json name"

  attr_reader :github, :hub

  def initialize(repository)
    # What GitHub has of the owner acme: the project invoice, with a release,
    # and a repository for its recipes. A person's gh reaches it too.
    @folder = Dir.mktmpdir
    @github = GitHubStandIn.new.start
    @hub = FakeGh.new(@folder)
    @server = BareTrunk.new(File.join(@folder, "server"), repository)
  end

  def self.answers
    { "invoice" => RecipeServer::SAID, "homebrew-tap" => { "default_branch" => "trunk" },
      "scoop-bucket" => { "default_branch" => "trunk" } }
  end

  def fill(files = { "README.md" => "# Recipes\n" })
    @server.push(files)
    ConnectedOwner.answers.each { |repository, said| github.on("GET /repos/acme/#{repository}", said) }
    release("invoice-x86_64-linux.tar.gz")
    hub.say(LIST, "[]")
  end

  def release(*names)
    assets = names.map { { "name" => it, "url" => "x", "digest" => "sha256:#{'e' * 64}" } }
    found = { "tag_name" => "v1.2.0", "draft" => false, "prerelease" => false, "assets" => assets }
    github.on("GET /repos/acme/invoice/releases?per_page=100", names.empty? ? [] : [found])
  end

  def leave
    github.stop
    FileUtils.rm_r(@folder)
  end

  def places = { github: github.url, server: @server.server_url, program: hub.program }
end
