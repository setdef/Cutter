# frozen_string_literal: true

require "test_helper"
require "support/init_test_case"

class InitWrittenTest < InitTestCase
  def test_leaves_no_file_but_the_two_it_wrote
    open_repository do |root|
      cutter("init", "-C", root)

      assert_equal([["cutter.yml"], ["build-cop.yml"]],
                   [".config", ".github/workflows"].map { Dir.children(File.join(root, it)) })
    end
  end

  def test_refuses_a_folder_it_cant_write_in
    add(".config" => "")

    assert_equal [2, "", "cutter: can't write .config/cutter.yml: File exists\n", nil], init
  end

  def test_refuses_an_answer_that_the_settings_file_gives_already
    add(SETTINGS => "trunk: main\n")

    assert_equal "cutter: .config/cutter.yml is there already, so say there what the repository releases, and leave " \
                 "out --changelog and --package\n", init("--changelog", "CHANGELOG.md")[2]
  end

  def test_refuses_a_settings_file_that_cutter_cant_use
    add(SETTINGS => "title: Invoice\n")

    assert_equal "cutter: Cutter can't use .config/cutter.yml: title is not a setting of Cutter's; run cutter lint\n",
                 init[2]
  end

  def test_writes_lines_that_end_with_a_line_feed_alone
    refute_includes init("--changelog", "docs/CHANGELOG.md").last, "\r"
  end

  def test_pins_the_tag_of_the_release_it_is
    built(Cutter::CommandLine::Build.new(version: "3.0.0", commit: PIN))

    assert_includes init[1], "prepare.yml@v3.0.0\n"
    assert_includes cop, "build-cop.yml@v3.0.0\n"
  end

  def test_says_where_the_jobs_are_documented_without_a_commit
    Dir.mktmpdir do |folder|
      built(Cutter::CommandLine::Build.new(folder))

      assert_includes init[1], "Add the jobs prepare and release to the workflow that runs your tests, as " \
                               "https://github.com/setdef/Cutter/blob/trunk/docs/how-to/cutter-init.md shows.\n"
    end
  end
end
