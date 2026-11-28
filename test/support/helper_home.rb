# frozen_string_literal: true

require "open3"
require "shellwords"
require "stringio"
require "tmpdir"
require "cutter/git"

# A home folder whose .gitconfig names a credential helper that answers for
# any host, and that writes a marker file when git runs it.
class HelperHome
  QUESTION = "protocol=https\nhost=github.com\n\n"

  # Yields a home folder, and deletes it afterward.
  def self.open = Dir.mktmpdir { |folder| yield new(folder) }

  attr_reader :folder

  def initialize(folder)
    @folder = folder
    @marker = File.join(folder, "helper-ran")
    File.write(File.join(folder, ".gitconfig"), %([credential]\n\thelper = "!#{helper}"\n))
  end

  # The variables that make a program take this folder for its home.
  def variables = { "HOME" => folder, "USERPROFILE" => folder, "GIT_TERMINAL_PROMPT" => "0" }

  # Runs git as it asks its credential helpers for GitHub's credentials, with
  # `extra` variables besides this home's.
  def ask(extra = {})
    Open3.capture2(variables.merge(extra), "git", "credential", "fill", stdin_data: QUESTION)
  end

  # Returns the settings that Cutter's git reads, as this home's program.
  def settings = Cutter::Git.new(folder, StringIO.new).run(%w[config --list], variables:)

  def helper_ran? = File.exist?(@marker)

  private

  def helper = "touch #{Shellwords.escape(@marker)}; echo username=helper; echo password=helper"
end
