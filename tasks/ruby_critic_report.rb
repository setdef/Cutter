# frozen_string_literal: true

require "json"
require "tmpdir"
require_relative "ruby_critic_report/analysed_file"

class RubyCriticReport
  # Runs RubyCritic's own executable, with the paths it analyzes read from
  # standard input instead of its command line. Every system limits a command
  # line (Windows to 32,767 characters), and the paths grow with the project.
  # The executable is loaded, not reimplemented, so that RubyCritic parses
  # these arguments as it parses a command line's.
  RUN = <<~RUBY
    executable, *options = ARGV
    ARGV.replace(options + $stdin.read.split("\\0"))
    load executable
  RUBY

  def initialize(paths)
    @paths = paths
  end

  def problems
    # RubyCritic given no paths analyzes the current directory instead, so no
    # paths has no problems rather than a run of RubyCritic.
    return [] if @paths.empty?

    Dir.mktmpdir { |directory| entries_in(directory) }.flat_map { |entry| AnalysedFile.new(entry).problems }
  end

  private

  def entries_in(directory)
    list = File.join(directory, "paths")
    File.binwrite(list, @paths.join("\0"))
    system(Gem.ruby, "-e", RUN, "--", Gem.bin_path("rubycritic", "rubycritic"), "--format", "json", "--no-browser",
           "--path", directory, in: list, out: File::NULL, exception: true)
    JSON.parse(File.read(File.join(directory, "report.json"))).fetch("analysed_modules")
  end
end
