# frozen_string_literal: true

require "support/canned_release"

# The answers GitHub gives while Cutter releases v0.4.0, an annotated tag, and
# something is amiss.
class CannedTrouble < CannedRelease
  # Answers every request but the one for the run's jobs, which it answers
  # with a 500 whose body holds the token, which a run that fails mustn't
  # write.
  def failing_release
    release("tag")
    stand_in.on(JOBS, { message: "secret-token" }, 500)
  end

  # Answers every request while the draft release numbered `id` of v0.4.0 is
  # on GitHub.
  def release_over_draft(id)
    release("tag")
    stand_in.on("GET #{REPO}/releases?per_page=100", [{ id:, tag_name: "v0.4.0", draft: true }])
    stand_in.on("DELETE #{REPO}/releases/#{id}", {}, 204)
  end
end
