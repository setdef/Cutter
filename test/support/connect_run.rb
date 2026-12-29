# frozen_string_literal: true

require "stringio"
require "cutter/command_line/connect"
require "cutter/command_line/program"
require "cutter/command_line/rubygems_channel"
require "support/fake_gh"
require "support/tagged_repository"

ConnectRun = Data.define(:status, :out, :err)

class ConnectRun
  WORKFLOW = <<~YAML
    on: push
    jobs:
      rubygems:
        uses: setdef/Cutter/.github/workflows/rubygems.yml@v2.3.0
        with:
          environment: rubygems
  YAML
  ORIGIN = %w[remote add origin git@github.com:ACME/invoice.git].freeze

  def self.of(url, input, words)
    TaggedRepository.open({ ".github/workflows/ci.yml" => WORKFLOW }, []) do |root|
      system("git", "-C", root, *ORIGIN, exception: true)
      with_gh(url) { run(["connect", "rubygems", "-C", root, *words], input, commands(url, it)) }
    end
  end

  def self.with_gh(url) = Dir.mktmpdir { yield FakeGh.new(it).reach(url).program }

  def self.run(words, input, commands)
    out = StringIO.new
    err = StringIO.new
    new(Cutter::CommandLine::Program.new({}, out, err, input, commands:).run(words), out.string, err.string)
  end

  def self.commands(url, program)
    channel = Cutter::CommandLine::RubyGemsChannel.new(github: url, rubygems: url, program:)
    { "connect" => Cutter::CommandLine::Connect.new({ "rubygems" => channel }) }
  end

  def end = err.lines(chomp: true).last

  def stop = [status, self.end, said]

  def said = out[/^invoice: (.*)/, 1]
end
