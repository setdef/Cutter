# frozen_string_literal: true

require "stringio"
require "cutter/command_line/connect"
require "cutter/command_line/program"
require "cutter/command_line/rubygems_channel"
require "support/tagged_repository"

ConnectRun = Data.define(:status, :out, :err)

class ConnectRun
  WORKFLOW = <<~YAML
    on: push
    jobs:
      rubygems:
        uses: setdef/Cutter/.github/workflows/rubygems.yml@v2.3.0
  YAML
  ORIGIN = %w[remote add origin git@github.com:ACME/invoice.git].freeze

  def self.of(url, input, words)
    TaggedRepository.open({ ".github/workflows/ci.yml" => WORKFLOW }, []) do |root|
      system("git", "-C", root, *ORIGIN, exception: true)
      run(["connect", "rubygems", "-C", root, *words], input, commands(url))
    end
  end

  def self.run(words, input, commands)
    out = StringIO.new
    err = StringIO.new
    new(Cutter::CommandLine::Program.new({}, out, err, input, commands:).run(words), out.string, err.string)
  end

  def self.commands(url)
    channel = Cutter::CommandLine::RubyGemsChannel.new(github: url, rubygems: url)
    { "connect" => Cutter::CommandLine::Connect.new({ "rubygems" => channel }) }
  end

  def end = err.lines(chomp: true).last

  def stop = [status, self.end, said]

  def said = out[/^invoice: (.*)/, 1]
end
