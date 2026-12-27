# frozen_string_literal: true

require "stringio"
require "cutter/command_line/connect"
require "cutter/command_line/program"
require "cutter/winget_account/channel"
require "support/keyboard"
require "support/tagged_repository"
require "support/winget_owner"

class ConnectWinGetTestCase < Minitest::Test
  WORKFLOW = ".github/workflows/ci.yml"
  JOB = <<~YAML
    on: push
    jobs:
      winget:
        uses: setdef/Cutter/.github/workflows/winget.yml@v2.6.0
        with:
          releases: x
          environment: winget
        secrets:
          account-token: ${{ secrets.WINGET_TOKEN }}
  YAML
  FILES = { WORKFLOW => JOB, ".config/cutter.yml" => "winget: {package: Acme.Invoice, account: acme-bot}\n" }.freeze

  def setup = @owner = WinGetOwner.new

  def teardown = owner.leave

  private

  # The last run's exit status, standard output, and standard error.
  attr_reader :owner, :status, :out, :err

  def asked = owner.hub.asked

  def given = owner.hub.given(WinGetOwner::SET)

  def connect(*words, answer: "a-token\n", files: FILES)
    TaggedRepository.open(files, []) do |root|
      system("git", "-C", root, "remote", "add", "origin", "https://github.com/acme/invoice.git", exception: true)
      run_in(root, words, Keyboard.new(answer))
    end
  end

  def run_in(root, words, keyboard)
    wrote = Array.new(2) { StringIO.new }
    program = Cutter::CommandLine::Program.new({}, *wrote, keyboard, commands:)
    @status = program.run(["connect", "winget", "-C", root, *words])
    @out, @err = wrote.map(&:string)
  end

  def commands
    channel = Cutter::WinGetAccount::Channel.new(**owner.places)
    { "connect" => Cutter::CommandLine::Connect.new({ "winget" => channel }) }
  end

  def assert_refused(reason, ...)
    connect(...)

    assert_equal [2, []], [status, asked.grep(/set|PUT/)]
    assert_includes err, reason
  end
end
