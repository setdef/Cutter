# frozen_string_literal: true

require "json"
require "stringio"
require "cutter/command_line/channel_work"
require "cutter/npm_account/channel"
require "support/fake_shell"
require "support/site_test_case"

class NpmChannelTestCase < SiteTestCase
  Job = Data.define(:workflow, :environment)
  Console = Data.define(:err, :input)
  # The clone that the command runs in, whose remote has the name in capitals.
  Project = Data.define(:console, :environment) do
    def name = "ACME/invoice"

    def job(_workflow) = Job.new("ci.yml", environment)
  end
  Npm = Data.define(:shell) do
    def new(_url, _home, _log) = shell
  end
  class Seen
    attr_reader :lines

    def initialize = @lines = []

    def made(connection) = lines << connection.line
  end
  # What npm trust list writes for the publisher that the command makes.
  LISTED = JSON.pretty_generate({ "id" => "u1", "type" => "github", "file" => "ci.yml", "repository" => "acme/invoice",
                                  "permissions" => ["createPackage"] })

  def initialize(name)
    super
    @shell = FakeShell.new({ "trust list" => ["", LISTED] })
  end

  def setup
    super
    stand_in.on("GET /repos/ACME/invoice", { "full_name" => "acme/invoice" })
  end

  private

  def asked = @shell.asked

  def npm_says(answers)
    @shell = FakeShell.new({ "trust list" => ["", LISTED], **answers })
  end

  def npm_has(packages) = packages.each { |name, version| has("/#{name.sub('/', '%2f')}", version) }

  def has(path, version)
    # nil stands for a package that npm doesn't have.
    stand_in.on("GET #{path}/latest", { "version" => version }.compact, version ? 200 : 404)
    stand_in.on("GET #{path}?write=true", { "versions" => {} })
  end

  def plan(*names, environment: "")
    channel(stand_in.url).plan(names, Project.new(Console.new(log, StringIO.new), environment))
  end

  def channel(url) = Cutter::NpmAccount::Channel.new(github: url, npm: url, shell: Npm.new(@shell))

  def connect(*, **)
    # Gives how each package went, as the command says it.
    Seen.new.tap { |view| Cutter::CommandLine::ChannelWork.new("npm", plan(*, **)).carry_out(view) }.lines
  end
end
