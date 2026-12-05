# frozen_string_literal: true

require "test_helper"
require "support/init_replaced_test_case"

class InitReplacedTest < InitReplacedTestCase
  def test_keeps_the_backport_policy_of_the_file_it_writes_over
    add(SETTINGS => BACKPORTS)

    assert_equal [0, "#{SCHEMA}#{KEPT}"], init("--force").values_at(0, 3)
  end

  def test_writes_the_settings_it_moves_before_the_keys_it_keeps
    add(SETTINGS => "title: Receipt\n#{BACKPORTS}")
    workflow("ci.yml", RELEASE)

    assert_equal "#{CALLED_SCHEMA}changelog: \"docs/CHANGELOG.md\"\ntitle: \"Invoice\"\n" \
                 "record-command: \"sed -i x lib/v.rb\\n\"\n#{KEPT}",
                 init("--force").last
  end

  def test_shows_the_keys_it_keeps_with_dry_run
    add(SETTINGS => BACKPORTS)

    assert_equal "Would write .config/cutter.yml:\n\n#{"#{SCHEMA}#{KEPT}".gsub(/^/, '  ')}",
                 init("--force", "--dry-run")[1][/\AWould write.*?\n\n(?: {2}.*\n)+/]
  end

  def test_leaves_the_file_as_it_is_when_it_has_nothing_to_write
    workflow("ci.yml", RELEASE.sub("title: Invoice", "title: ${{ github.event.repository.name }}"))
    add(SETTINGS => BACKPORTS)

    assert_equal [1, BACKPORTS], init("--force").values_at(0, 3)
  end

  def test_keeps_the_policy_of_the_file_it_is_given_with_config
    add("tmp/policy.yml" => BACKPORTS)

    open_repository do |root|
      status, = cutter("init", "-C", root, "--force", "--config", "tmp/policy.yml")

      assert_equal [0, "#{SCHEMA}#{KEPT}"], [status, TaggedRepository.read(root, "tmp/policy.yml")]
    end
  end

  def test_keeps_the_version_files_of_each_package_it_writes_and_of_no_other
    add(SETTINGS => PACKAGE_FILES)
    workflow("ci.yml", RELEASE.sub("    changelog: docs/CHANGELOG.md\n      record",
                                   "    packages: |\n        invoice/ gems/invoice/CHANGELOG.md\n        " \
                                   "receipt/ gems/receipt/CHANGELOG.md\n      record"))

    assert_includes init("--force").last, "packages:\n  - prefix: \"invoice/\"\n    changelog: " \
                                          "\"gems/invoice/CHANGELOG.md\"\n    version-files:\n      - path: " \
                                          "\"lib/invoice/version.rb\"\n        kind: \"version.rb\"\n  - prefix: " \
                                          "\"receipt/\"\n    changelog: \"gems/receipt/CHANGELOG.md\"\ntitle:"
  end

  def test_asks_for_no_file_that_does_not_exist
    assert_equal [0, "#{SCHEMA}{}\n"], init("--force").values_at(0, 3)
  end
end
