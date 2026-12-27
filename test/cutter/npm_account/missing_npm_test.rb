# frozen_string_literal: true

require "test_helper"
require "tmpdir"
require "cutter/npm_account/shell"

class NpmAccountMissingNpmTest < Minitest::Test
  Home = Data.define(:folder) do
    def variables = { "PATH" => folder }
  end

  def test_says_that_npm_is_missing
    error = Dir.mktmpdir do |folder|
      shell = Cutter::NpmAccount::Shell.new("https://npm", Home.new(folder), nil)
      assert_raises(Cutter::CommandLine::Refusal) { shell.version }
    end

    assert_equal Cutter::NpmAccount::Shell::MISSING, error.message
  end
end
