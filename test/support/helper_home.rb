# frozen_string_literal: true

require "open3"
require "shellwords"
require "stringio"
require "tmpdir"
require "cutter/git"

class HelperHome
  QUESTION = "protocol=https\nhost=github.com\n\n"

  def self.open = Dir.mktmpdir { |folder| yield new(folder) }

  attr_reader :folder

  def initialize(folder)
    @folder = folder
    @marker = File.join(folder, "helper-ran")
    File.write(File.join(folder, ".gitconfig"), %([credential]\n\thelper = "!#{helper}"\n))
  end

  def variables = { "HOME" => folder, "USERPROFILE" => folder, "GIT_TERMINAL_PROMPT" => "0" }

  def ask(extra = {})
    Open3.capture2(variables.merge(extra), "git", "credential", "fill", stdin_data: QUESTION)
  end

  def settings = Cutter::Git.new(folder, StringIO.new).run(%w[config --list], variables:)

  def helper_ran? = File.exist?(@marker)

  private

  def helper = "touch #{Shellwords.escape(@marker)}; echo username=helper; echo password=helper"
end
