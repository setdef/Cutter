# frozen_string_literal: true

require "stringio"
require "cutter/command_line/channel_work"
require "cutter/npm_account/channel"
require "support/fake_gh"
require "support/npm_answers"
require "support/npm_project"
require "support/npm_release"
require "support/site_test_case"

class NpmChannelTestCase < SiteTestCase
  include NpmAnswers

  Console = Data.define(:err, :input)
  class Seen
    attr_reader :lines

    def initialize = @lines = []

    def made(connection) = lines << connection.line
  end

  def initialize(name)
    super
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

  def release = NpmRelease.new(hub)

  def built(...) = release.built(...)

  def plan(*names, environment: "npm")
    channel(stand_in.url).plan(names, NpmProject.new(Console.new(log, StringIO.new), environment))
  end

  def channel(url)
    Cutter::NpmAccount::Channel.new(github: url, npm: url, shell: Npm.new(shell), program: hub.reach(url).program)
  end

  def connect(*, **)
    # Gives how each package went, as the command says it.
    Seen.new.tap { |view| Cutter::CommandLine::ChannelWork.new("npm", plan(*, **)).carry_out(view) }
        .lines.grep_v(/\Aenvironment npm: /)
  end
end
