# frozen_string_literal: true

require "json"
require "tmpdir"
require_relative "ruby_critic_report/analysed_file"

class RubyCriticReport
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
    system(Gem.ruby, Gem.bin_path("rubycritic", "rubycritic"), "--format", "json", "--no-browser",
           "--path", directory, *@paths, out: File::NULL, exception: true)
    JSON.parse(File.read(File.join(directory, "report.json"))).fetch("analysed_modules")
  end
end
