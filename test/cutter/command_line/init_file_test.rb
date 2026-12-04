# frozen_string_literal: true

require "test_helper"
require "support/init_test_case"

class InitFileTest < InitTestCase
  OLD = "title: Invoice\n"

  def test_refuses_to_write_over_a_settings_file
    add(SETTINGS => OLD)

    assert_equal [1, "", "cutter: .config/cutter.yml exists; run cutter lint to check it, or pass --force to " \
                         "write over it\n", OLD],
                 init
  end

  def test_writes_over_a_settings_file_with_force
    add(SETTINGS => OLD)

    assert_equal [0, "#{SCHEMA}{}\n"], init("--force").values_at(0, 3)
  end

  def test_refuses_to_write_over_a_symbolic_link_that_points_nowhere
    add(".config/keep" => "")
    open_repository do |root|
      File.symlink("missing.yml", File.join(root, SETTINGS))

      assert_equal 1, cutter("init", "-C", root).first
    end
  end
end
