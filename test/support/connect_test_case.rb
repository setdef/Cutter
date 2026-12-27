# frozen_string_literal: true

require "stringio"
require "support/canned_channel"
require "support/tagged_repository"
require "cutter/command_line/connect"
require "cutter/command_line/program"

class ConnectTestCase < Minitest::Test
  # A CI workflow with a job that calls Cutter's workflow for the channel.
  WORKFLOW = <<~YAML
    on: push
    jobs:
      canned:
        uses: setdef/Cutter/.github/workflows/canned.yml@v2.3.0
  YAML

  def initialize(name)
    super
    @channel = CannedChannel.new({ "@acme/invoice" => nil })
  end

  private

  def channel(outcomes = nil)
    @channel = CannedChannel.new(outcomes) if outcomes
    @channel
  end

  def connect(*words)
    out = StringIO.new
    err = StringIO.new
    commands = { "connect" => Cutter::CommandLine::Connect.new({ "canned" => @channel }) }
    status = Cutter::CommandLine::Program.new({}, out, err, StringIO.new, commands:).run(["connect", *words])
    [status, out.string, err.string]
  end

  def project(files, origin: "https://github.com/acme/invoice.git")
    TaggedRepository.open(files, []) do |root|
      system("git", "-C", root, "remote", "add", "origin", origin, exception: true) if origin
      connect("canned", "-C", root)
      yield @channel.asked.last
    end
  end
end
