# frozen_string_literal: true

require "support/app_key"
require "support/canned_stable"

# A kind of run of exe/record for v1.0.0, which moves stable from the commit
# of v0.3.2: whether the caller gave a GitHub App, whose key follows the
# token on standard input, and whether the released commit's workflow folder
# has another tree, b, than the default branch's, a, and GitHub refuses the
# run's token the move.
StableRecordKind = Data.define(:app, :differing)

class StableRecordKind
  TOKEN = "secret-token"

  def variables = { "GITHUB_REF_NAME" => "v1.0.0", "CUTTER_APP_ID" => app ? "1234" : "" }

  def input = app ? "#{TOKEN}\n#{AppKey::PEM}" : TOKEN

  def answer(stand_in)
    CannedStable.new(stand_in).answer(differing ? "b" : "a")
    stand_in.refuse("PATCH #{CannedRelease::REPO}/git/refs/heads/stable", TOKEN) if differing
  end
end
