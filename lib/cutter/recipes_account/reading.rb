# frozen_string_literal: true

require_relative "../github/connection"
require_relative "gh_reader"
require_relative "login"

module Cutter
  module RecipesAccount
    module Reading
      ALONE = "Cutter: gh has no login for github.com, so cutter reads GitHub without one. GitHub allows 60 such " \
              "requests an hour from one address; gh auth login gets past that."

      def self.of(hub, url, log)
        # Through gh, so that cutter never sees the login.
        return GhReader.new(hub) if Login.there?(hub)

        log.puts ALONE
        GitHub::Connection.new(url, "", log)
      end
    end
  end
end
