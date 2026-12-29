# frozen_string_literal: true

require "cutter/pypi_account/channel"
require "support/connect_run"
require "support/keyboard"
require "support/rubygems_stand_in"
require "support/tagged_repository"

class PyPIConnectTestCase < Minitest::Test
  JOB = <<~YAML
    on: push
    jobs:
      pypi:
        continue-on-error: true
        environment: pypi
        steps:
          - uses: setdef/Cutter/pypi@v2.6.0
  YAML
  MANIFEST = "[project]\nname = \"Acme_Invoice\"\n"

  def initialize(name)
    super
    @stand_in = RubyGemsStandIn.new
    @files = { ".github/workflows/ci.yml" => JOB, "pyproject.toml" => MANIFEST }
  end

  def setup
    @stand_in.start
    @stand_in.on("GET /repos/ACME/invoice", { "full_name" => "acme/invoice" })
    pypi_lacks("acme-invoice")
  end

  def teardown = @stand_in.stop

  private

  def pypi_has(*names) = names.each { @stand_in.on("GET /simple/#{it}/", { "files" => [] }) }

  def pypi_lacks(*names) = names.each { @stand_in.on("GET /simple/#{it}/", {}, 404) }

  def cloned(files)
    @files = @files.merge(files)
  end

  def url = @stand_in.url

  def requests = @stand_in.requests

  def pypi_says(status, text) = @stand_in.says("GET /simple/acme-invoice/", status, text)

  def connect(*words, input: Keyboard.typing("", ""))
    TaggedRepository.open(@files, []) do |root|
      system("git", "-C", root, *ConnectRun::ORIGIN, exception: true)
      ConnectRun.with_gh(url) { ConnectRun.run(["connect", "pypi", "-C", root, *words], input, commands(it)) }
    end
  end

  def commands(program)
    channel = Cutter::PyPIAccount::Channel.new(github: url, pypi: url, program:)
    { "connect" => Cutter::CommandLine::Connect.new({ "pypi" => channel }) }
  end
end
