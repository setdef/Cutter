# frozen_string_literal: true

require "support/canned_release"

class CannedTrouble < CannedRelease
  def failing_release
    release("tag")
    # The body holds the token, which a run that fails mustn't write.
    stand_in.on(JOBS, { message: "secret-token" }, 500)
  end

  def release_over_draft(id)
    release("tag")
    stand_in.on("GET #{REPO}/releases?per_page=100", [{ id:, tag_name: "v0.4.0", draft: true }])
    stand_in.on("DELETE #{REPO}/releases/#{id}", {}, 204)
  end
end
