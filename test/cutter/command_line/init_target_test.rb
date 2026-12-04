# frozen_string_literal: true

require "test_helper"
require "support/init_test_case"

class InitTargetTest < InitTestCase
  def test_writes_the_file_it_is_given_with_config_from_the_folder_it_runs_in
    add("lib/keep" => "")

    open_repository do |root|
      out = cutter("init", "-C", File.join(root, "lib"), "--config", "cutter.yml")[1]

      assert_equal ["Wrote cutter.yml.\n\nNext, run cutter lint to check it, then commit cutter.yml and push it.\n",
                    "#{SCHEMA}{}\n"],
                   [out, File.binread(File.join(root, "lib/cutter.yml"))]
    end
  end

  def test_refuses_standard_output_as_the_file_to_write
    assert_equal [2, "", "cutter: init writes a file, not standard output\n", nil],
                 init("--config", "-")
  end

  def test_leaves_no_file_but_the_settings_file
    open_repository do |root|
      cutter("init", "-C", root)

      assert_equal([".config/cutter.yml"], Dir.children(File.join(root, ".config")).map { ".config/#{it}" })
    end
  end

  def test_leaves_no_file_behind_when_it_cant_rename_the_one_it_wrote
    add("#{SETTINGS}/keep" => "")

    open_repository do |root|
      assert_equal [2, ["cutter.yml"]], [cutter("init", "-C", root, "--force").first,
                                         Dir.children(File.join(root, ".config"))]
    end
  end

  def test_writes_lines_that_end_with_a_line_feed_alone
    refute_includes init("--changelog", "docs/CHANGELOG.md").last, "\r"
  end

  def test_refuses_a_folder_it_cant_write_in
    add(".config" => "")

    assert_equal [2, "", "cutter: can't write .config/cutter.yml: File exists\n", nil], init
  end
end
