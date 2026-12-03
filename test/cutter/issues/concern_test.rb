# frozen_string_literal: true

require "test_helper"
require "cutter/issues/concern"

class IssuesConcernTest < Minitest::Test
  RUN = "[Run 7](https://github.com/acme/invoice/actions/runs/7)"
  BODY = <<~BODY.chomp
    <!-- cutter-issue build-cop+trunk -->

    **What happened**

    ```text
    trunk: CI run 2 failed.
    It conflicts in @acme/a.rb.
    ```

    **What Cutter tried**

    It ran the failed jobs again.

    **What to do**

    Fix trunk.

    #{RUN} filed or last updated this issue. Cutter updates this issue while the problem lasts, and closes it once a later run finds the work done or the cause gone.
  BODY

  def test_writes_what_happened_in_code_then_what_cutter_tried_and_what_to_do_with_the_run
    concern = Cutter::Issues::Concern.new(key: "build-cop trunk", title: "Cutter's build cop leaves trunk red",
                                          happened: ["trunk: CI run 2 failed.", "It conflicts in @acme/a.rb."],
                                          tried: "It ran the failed jobs again.", todo: "Fix trunk.")

    assert_equal BODY, concern.body(RUN)
  end
end
