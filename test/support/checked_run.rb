# frozen_string_literal: true

require "support/summarized_run"

module CheckedRun
  CHECK = File.expand_path("../../exe/homebrew-check", __dir__)

  def self.of(exe, input, variables)
    # As the workflow does: a job with no key has Homebrew check the formulas,
    # and hands what it found to the job that pushes.
    given = variables.except("CUTTER_APP_ID", "CUTTER_CHECKED")
    *checked, outputs = SummarizedRun.with_outputs(CHECK, "run-token\n", given)
    pushed = SummarizedRun.of(exe, input, { "CUTTER_CHECKED" => outputs[/^checked=(.*)$/, 1].to_s, **variables,
                                            "CUTTER_ARTIFACT" => "" })
    [[checked.first, pushed.first].max, *checked.drop(1).zip(pushed.drop(1)).map(&:join)]
  end
end
