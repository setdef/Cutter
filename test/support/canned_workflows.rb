# frozen_string_literal: true

module CannedWorkflows
  # GitHub's answers to a listing of `.github`, shaped as its REST API
  # documents them, cut to the fields Cutter reads: a workflow folder of the
  # tree a on the default branch, and of `tree` at `commit`.
  LISTING = "GET /repos/acme/invoice/contents/.github"

  def self.answer(stand_in, commit, tree)
    stand_in.on("#{LISTING}?ref=#{commit}", [{ name: "workflows", type: "dir", sha: tree * 40 }])
    stand_in.on(LISTING, [{ name: "workflows", type: "dir", sha: "a" * 40 }])
  end
end
