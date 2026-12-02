# frozen_string_literal: true

module CannedApp
  # GitHub's answers to a GitHub App that mints a token of its installation
  # on acme/invoice, shaped as its REST API documents them, cut to the
  # fields Cutter reads.
  INSTALLATION = "GET /repos/acme/invoice/installation"
  TOKENS = "POST /app/installations/42/access_tokens"
  TOKEN = "ghs_app-token"

  def self.answer(stand_in)
    stand_in.on(INSTALLATION, { id: 42 })
    stand_in.on(TOKENS, { token: TOKEN, expires_at: "2026-12-02T10:30:00Z" }, 201)
  end
end
