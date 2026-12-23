# frozen_string_literal: true

require "open3"
require "test_helper"

class TestCommandTest < Minitest::Test
  def test_names_no_test_file_so_that_more_tests_do_not_lengthen_it
    command, error, status = Open3.capture3(Gem.ruby, Gem.bin_path("rake", "rake"), "test:cmd",
                                            chdir: File.expand_path("..", __dir__))

    assert_predicate status, :success?, error
    refute_includes command, "_test.rb"
  end
end
