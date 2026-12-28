# frozen_string_literal: true

require "json"
require "stringio"
require "cutter/command_line/channel_work"
require "cutter/npm_account/channel"
require "support/fake_gh"
require "support/fake_shell"
require "support/npm_project"
require "support/npm_release"
require "support/site_test_case"

class NpmChannelTestCase < SiteTestCase
  Console = Data.define(:err, :input)
  Npm = Data.define(:shell) do
    def new(url, home, _log) = shell.at(url, home)
  end
  class Seen
    attr_reader :lines

    def initialize = @lines = []

    def made(connection) = lines << connection.line
  end
  # What npm trust list writes for the publisher that the command makes.
  LISTED = JSON.pretty_generate({ "id" => "u1", "type" => "github", "file" => "ci.yml", "repository" => "acme/invoice",
                                  "environment" => "npm", "permissions" => ["createPackage"] })

  def initialize(name)
    super
    @shell = FakeShell.new({ "trust list" => ["", LISTED] })
    @folder = Dir.mktmpdir
    @hub = FakeGh.new(@folder)
  end

  def setup
    super
    stand_in.on("GET /repos/ACME/invoice", { "full_name" => "acme/invoice" })
    release.out("v0.4.0", "https://github.com/acme/invoice/actions/runs/77 made this commit.")
  end

  def teardown
    super
    FileUtils.rm_r(@folder)
  end

  private

  attr_reader :hub

  def asked = @shell.asked

  def release = NpmRelease.new(hub)

  def built(...) = release.built(...)

  def npm_says(answers)
    @shell = FakeShell.new({ "trust list" => ["", LISTED], **answers })
  end

  def npm_has(packages) = packages.each { |name, version| has("/#{name.sub('/', '%2f')}", version) }

  def has(path, version)
    # nil stands for a package that npm doesn't have.
    stand_in.on("GET #{path}/latest", { "version" => version }.compact, version ? 200 : 404)
    stand_in.on("GET #{path}?write=true", { "versions" => {} })
  end

  def plan(*names, environment: "npm")
    channel(stand_in.url).plan(names, NpmProject.new(Console.new(log, StringIO.new), environment))
  end

  def channel(url)
    Cutter::NpmAccount::Channel.new(github: url, npm: url, shell: Npm.new(@shell), program: hub.program)
  end

  def connect(*, **)
    # Gives how each package went, as the command says it.
    Seen.new.tap { |view| Cutter::CommandLine::ChannelWork.new("npm", plan(*, **)).carry_out(view) }
        .lines.grep_v(/\Aenvironment npm: /)
  end
end
