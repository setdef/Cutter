# frozen_string_literal: true

module PinText
  OLD_COMMIT = "45614e286764e5ac445f46cb77b7e270d2010428"
  NEW_COMMIT = "4035b18fb5a91861a1b5955dd6b9e19d325ae5e7"
  WORKFLOW = "setdef/Cutter/.github/workflows/release.yml"

  private

  def pin(commit: OLD_COMMIT, version: "0.2.0", workflow: WORKFLOW)
    "    uses: #{workflow}@#{commit} # v#{version}\n"
  end

  def raised = pin(commit: NEW_COMMIT, version: "0.3.0")
end
