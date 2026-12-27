# frozen_string_literal: true

require "test_helper"
require "cutter/settings"

class SettingsWinGetReadTest < Minitest::Test
  Repository = Struct.new(:text) { def file(_path, _commit) = text }
  READ = ->(text) { Cutter::Settings.winget({ "GITHUB_SHA" => "4f2a9c1" }, Repository.new(text)) }

  def test_reads_the_packages_of_the_runs_commit
    assert_equal "acme-bot", READ.call("winget: {package: Acme.Invoice, account: acme-bot}\n").account
  end

  def test_reads_none_without_a_file_that_cutter_can_use
    [nil, "winget: 1\n"].each { assert_predicate READ.call(it), :none? }
  end
end
