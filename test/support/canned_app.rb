# frozen_string_literal: true

module CannedApp
  # GitHub's answers to a GitHub App that mints a token of its installation
  # on acme/invoice, shaped as its REST API documents them, cut to the
  # fields Cutter reads.
  INSTALLATION = "GET /repos/acme/invoice/installation"
  TOKENS = "POST /app/installations/42/access_tokens"
  TOKEN = "ghs_app-token"
  # Later than any test runs, so a token from these answers never expires.
  EXPIRES_AT = "2999-01-01T00:00:00Z"

  def self.token(value = TOKEN, expires_at: EXPIRES_AT) = { token: value, expires_at: }

  def self.answer(stand_in)
    stand_in.on(INSTALLATION, { id: 42 })
    stand_in.on(TOKENS, token, 201)
  end
end
