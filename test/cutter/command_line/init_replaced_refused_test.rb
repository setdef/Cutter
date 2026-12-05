# frozen_string_literal: true

require "test_helper"
require "support/init_replaced_test_case"

# init --force refuses a file Cutter can't use, since replacing it would drop
# a setting that Cutter can't read.
class InitReplacedRefusedTest < InitReplacedTestCase
  def test_refuses_a_file_cutter_cant_use
    add(SETTINGS => "title: 3\n")

    assert_equal [2, "", "cutter: can't write .config/cutter.yml over a file Cutter can't use: title is not a " \
                         "string; fix the file, or delete it, then run cutter init again\n", "title: 3\n"],
                 init("--force")
  end

  def test_refuses_a_file_that_is_no_yaml
    add(SETTINGS => "title: [\n")

    assert_equal [2, "title: [\n"], init("--force").values_at(0, 3)
  end

  def test_refuses_a_file_with_a_key_that_is_no_setting
    add(SETTINGS => "backport:\n  fixed: []\n")

    assert_includes init("--force")[2], "backport is not a setting of Cutter's"
  end

  def test_refuses_an_old_file_with_dry_run_too
    add(SETTINGS => "title: 3\n")

    assert_equal 2, init("--force", "--dry-run").first
  end

  def test_still_refuses_a_file_that_exists_without_force_before_it_reads_the_file
    add(SETTINGS => "title: 3\n")

    assert_equal 1, init.first
  end
end
