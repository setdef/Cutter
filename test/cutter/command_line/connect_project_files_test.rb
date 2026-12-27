# frozen_string_literal: true

require "test_helper"
require "support/connect_test_case"

class ConnectProjectFilesTest < ConnectTestCase
  FILES = { "fledge.kdl" => "npm \"@acme/invoice\" {\n", "CHANGELOG.md" => "- Renamed from @acme/bill.\n",
            "app.rb" => "\"@acme/receipt-app\"\n" }.freeze

  def test_knows_a_name_that_a_file_has_whole
    assert_equal [true, false, false], named("@acme/invoice", "@acme/receipt", "invoice")
  end

  def test_doesnt_count_a_name_that_only_markdown_has
    assert_equal [false], named("@acme/bill")
  end

  def test_reads_a_file_from_the_folder_the_options_give
    path = project(FILES) { it.path("dist/main.tgz") }

    assert File.absolute_path?(path)
    assert_equal "dist/main.tgz", path.split("/").last(2).join("/")
  end

  private

  def named(*words) = project(FILES) { |found| words.map { found.names?(it) } }
end
