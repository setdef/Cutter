# frozen_string_literal: true

require "test_helper"
require "support/init_workflows_test_case"

class InitWorkflowsTest < InitWorkflowsTestCase
  MOVED = <<~TEXT
    Wrote .config/cutter.yml.

    Delete these inputs from your workflows, which .config/cutter.yml holds now:
      .github/workflows/ci.yml, job version: changelog
      .github/workflows/ci.yml, job release: title, changelog, record-command

    Next, delete those inputs, run cutter lint to check .config/cutter.yml, then commit your changes and push them.
  TEXT

  def test_moves_the_inputs_of_the_release_and_version_workflows
    workflow("ci.yml", RELEASE)

    assert_equal [0, MOVED, "", "#{CALLED_SCHEMA}changelog: \"docs/CHANGELOG.md\"\ntitle: \"Invoice\"\n" \
                                "record-command: \"sed -i x lib/v.rb\\n\"\n"],
                 init
  end

  def test_moves_the_inputs_of_the_build_cop_under_its_key
    workflow("build-cop.yml", BUILD_COP)

    assert_equal "#{CALLED_SCHEMA}build-cop:\n  branches: [\"trunk\", \"main\"]\n  days: 0.5\n", init.last
  end

  def test_leaves_out_an_input_at_its_default_and_lists_it_to_delete
    workflow("ci.yml", RELEASE.sub("title: Invoice", "title: \"\"")
                              .sub("artifact: release", "release-without-tag: true")
                              .gsub("docs/CHANGELOG.md", "CHANGELOG.md").sub(/ +record-command.*\n.*\n/, ""))
    _, out, _, written = init

    assert_equal ["#{CALLED_SCHEMA}{}\n", "job release: release-without-tag, title, changelog\n"],
                 [written, out[/job release.*\n/]]
  end

  def test_moves_a_boolean_and_packages_in_their_types
    workflow("ci.yml", RELEASE.sub("artifact: release", "release-without-tag: false")
                              .sub("    changelog: docs/CHANGELOG.md\n      record",
                                   "    packages: |\n        invoice/ gems/invoice/CHANGELOG.md\n      record"))

    assert_includes init.last, "packages:\n  - prefix: \"invoice/\"\n    changelog: \"gems/invoice/CHANGELOG.md\"\n" \
                               "title: \"Invoice\"\nrecord-command: \"sed -i x lib/v.rb\\n\"\n" \
                               "release-without-tag: false\n"
  end
end
